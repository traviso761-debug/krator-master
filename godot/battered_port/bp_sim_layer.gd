extends Node3D
## Bè-tõ-pò's simulation (settlements/battered-port/PLAN-GODOT.md section 2), on Esper's model (esper/es_sim_layer.gd, whose
## public API and signals it keeps, so esper.gd's party wiring, es_host, npc_talk, es_fight's twin and es_dead run on it
## unchanged) with Skywatch's systems (skywatch/sw_sim_layer.gd: items, news, unrest, law, prices). Every record a
## Dictionary, every change to a stock or a purse booked.
##   data        godot/data/battered-port/battered-port-laid.json (the lots D1-D7 with their people, the ways with the cliff
##               stair and the quay-vault passage, the four hoists, the boom, the vault, the berths) and bp-sim.json (BP_SIM
##               on core/simulation: factions, roles with schedules and posts, places, economies, the four SIM.trade lines)
##   places      a place a lot: houses with a bed a resident, works with the tune's recipes, shops, taverns, stores, the quay
##               and the vault, guard posts; the tune's places tied to their lots (on.lot)
##   nav         the rim's and the cove's ways, joined where they cross; the cliff stair; the quay-vault tunnel; the four
##               hoists as links with a wait and a capacity (a cradle every HOIST_CYCLE minutes, HOIST_PEOPLE aboard), boarded
##               on their platforms and ridden along their beds as they are drawn
##   people      the census's 5,000 in their households (Unpainted Eternian exiles, Farport creoles, truce envoys), each with
##               a home, a bed, a post by the tune's roles and schedules, lazy needs, a household pantry and purse
##   economy     goods and money with a ledger (opening + made + imported - exported - consumed - spoiled - stolen =
##               closing, to the hundredth), recipes hourly for the hands present, shops restocked from the stores, wages
##   ships       the four trade lines' carriers come in through the jaws' throat on their timers, berth in the Kettle or the
##               cave vault, are unloaded and loaded by the riggers (porters with loads in their KInventory), and leave;
##               the hoists lift the quay's goods to the rim (and bring the ships' outbound down); six carters' hand carts
##               take them between the hoist tops and the rim's stores, by the ways people walk to their doors (sequential
##               headway >= 4.8 m, kept off the lots)
##   news        KNews: the ships bring their home ports' news and carry the town's out; townsfolk pass it on
##   unrest      KUnrest: shortages, hunger, unpaid wages, the Censorate at the door; the Council answers
##   law         KCrime: the player taking from a store, seen or not, the Ring's guards, standing; looting the dead
##   venture     the Eternal State's revenue cutter lands a boarding party for the Ring's ledgers on a calendar (the raid
##               of Esper turned to the sea): the Ring's guards sally, the hoist crews hold the line; fought for real near
##               the player (battered_port/bp_fight.gd on krator/party/kparty_combat.gd), rolled when far
## Esper's names are kept where the host calls them: `caravans` are the ships, `band` the Censorate's boarding party,
## `raid` a landing, the heroes "rigo" (the Ring's captain) and "kamal" (the turncoat censor-officer).

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const EsperClimate := preload("res://esper/es_climate.gd")
const EsDead := preload("res://esper/es_dead.gd")
const BpFight := preload("res://battered_port/bp_fight.gd")
const BpLegs := preload("res://battered_port/bp_legs.gd")
const BpShips := preload("res://battered_port/bp_ships.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KNews := preload("res://krator/news.gd")
const KUnrest := preload("res://krator/unrest.gd")
const KCrime := preload("res://krator/crime.gd")
const KTownFacing := preload("res://krator/sim/town/ktown_facing.gd")
const KTownFooting := preload("res://krator/sim/town/ktown_footing.gd")

const DATA_DIR := "res://data/battered-port/"
const SITE_PX := Vector2(435, 259)
const WALK_M_MIN := 72.0
const SLICE_MIN := 2.0
const EMBODY_EVERY := 0.45
const EMBODY_RADIUS := 75.0
const NEED_KEYS := ["eat", "drink", "sleep", "social", "rest"]
const DECAY := {"eat": 1.0 / 420.0, "drink": 1.0 / 260.0, "sleep": 1.0 / 1080.0, "social": 1.0 / 600.0, "rest": 1.0 / 500.0}
const MEAL := 0.35
const STAIR_SLOW := 0.6            # a climber's pace on the cliff stair, of the walking pace
const STAIR_COST := 1.6            # the stair's cost in the route, a metre of it
const STEEP := 0.25                # a built walk steeper than this is steps (bp_shore.gd)
# the hoists (PLAN.md 3.3): counterweighted twin cradles, 90 s a lift; one cradle up and one down every cycle
const HOIST_CYCLE := 4.0           # minutes between departures (the lift, the sluice, loading)
const HOIST_RIDE := 1.5            # minutes a ride
const HOIST_PEOPLE := 30           # people a cradle
const HOIST_GOODS := 60.0          # units of goods a cradle (12 crates)
const HOIST_COST_M := 230.0        # the hoist's weight in a route (a ride and the mean wait, in walking metres)
# the ships
const SHIP_M_MIN := 150.0          # in the Kettle and the throat, under oars and a reefed sail
const MAX_DWELL := 360.0
const PORTER_LOAD := 30.0          # units a porter carries a trip
const PORTER_STRENGTH := 16.0
# the carts (krator/wheeled.gd draws them in bp_ships.gd)
const CART_M_MIN := 54.0
const CART_CAP := 120.0
const CART_HEADWAY := 6.0          # the dispatcher's headway (the gate is 4.8 m)
const CART_LANE := 1.2

const PRICE := {"sweet_potato": 0.3, "taro": 0.3, "fish": 0.5, "wheat": 0.4, "rice": 0.45, "tea": 2.5, "alecap": 0.8, "coke_coal": 0.6,
	"nickel_steel": 4.0, "sail_hemp": 1.6, "celadon": 5.0, "uncensored_books": 6.0, "spider_silk": 9.0, "ria_amber": 7.0, "jade": 8.0,
	"paktong": 5.5, "alabaster": 4.5, "circuit_glass": 12.0, "saltpeter": 2.0, "tin": 2.4, "whale_oil": 1.8, "superconductors": 20.0, "ship_timber": 0.9}
## what each lot kind is in the town's life (posts: hands at once); keys below refine it
const LOT_KIND := {
	"dwelling-single": {"kind": "house", "acts": ["SLEEP", "EAT", "DRINK", "RELAX"]},
	"dwelling-multi": {"kind": "house", "acts": ["SLEEP", "EAT", "DRINK", "RELAX"]},
	"agriculture": {"kind": "terrace", "acts": ["WORK"], "hours": [6, 19], "posts": 4, "outdoor": true, "role": "bp_terrace"},
	"industry": {"kind": "works", "acts": ["WORK"], "hours": [6, 19], "posts": 6, "role": "bp_collier"},
	"industrial": {"kind": "works", "acts": ["WORK"], "hours": [6, 19], "posts": 6, "role": "bp_collier"},
	"shop": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [7, 21], "posts": 2, "role": "bp_factor", "shop": "food"},
	"tavern": {"kind": "tavern", "acts": ["EAT", "DRINK", "SOCIALIZE", "BUY", "WORK"], "hours": [9, 24], "posts": 3, "role": "bp_factor", "shop": "food"},
	"storage": {"kind": "store", "acts": ["WORK"], "hours": [6, 20], "posts": 2, "store": true, "role": "bp_factor"},
	"harbor": {"kind": "harbor", "acts": ["WORK", "SOCIALIZE"], "hours": [0, 24], "posts": 6, "outdoor": true, "role": "bp_rigger"},
	"civic": {"kind": "civic", "acts": ["WORK", "SOCIALIZE"], "hours": [7, 21], "posts": 4, "role": "bp_envoy"},
	"religious": {"kind": "shrine", "acts": ["SOCIALIZE", "RELAX", "PRAY"], "hours": [0, 24], "posts": 0},
	"defense": {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 6, "role": "guard"},
	"infrastructure": {"kind": "works", "acts": ["WORK", "DRINK"], "hours": [0, 24], "posts": 2, "role": "bp_rigger"},
}
## a lot key's recipe: the tune's place whose recipe its works run (every kiln of the ward runs the coke ovens' recipe)
const KEY_RECIPE := {"et_smithy": "bp.work.smithy", "et_kiln": "bp.work.coal", "et_lime_kiln": "bp.work.coal", "et_kelp_kiln": "bp.work.coal",
	"et_mine": "bp.work.coal", "et_quarry": "bp.work.coal", "et_porcelain": "bp.work.celadon", "et_tile_works": "bp.work.celadon",
	"et_printer": "bp.work.press", "et_paper_mill": "bp.work.press", "et_weaver": "bp.work.weaver", "et_tannery": "bp.work.weaver",
	"et_terraces": "bp.work.terrace", "et_mushroom_cellar": "bp.work.cellar", "et_brewhouse": "bp.work.cellar", "et_fish_landing": "bp.work.fish",
	"et_ferry_landing": "bp.work.fish", "et_canal_landing": "bp.work.fish", "et_dock": "bp.work.dock"}
## the tune's role for a recipe's hands (the roles' posts name five of them; the rest go to the nearest trade)
const RECIPE_ROLE := {"bp.work.smithy": "bp_smith", "bp.work.coal": "bp_collier", "bp.work.celadon": "bp_smith", "bp.work.press": "bp_factor",
	"bp.work.weaver": "bp_terrace", "bp.work.terrace": "bp_terrace", "bp.work.cellar": "bp_terrace", "bp.work.fish": "bp_mariner", "bp.work.dock": "bp_mariner"}
## what the works burn (the tune's recipes name only their outputs): the crucibles and kilns take coke
const RECIPE_IN := {"bp.work.smithy": {"coke_coal": 0.6}, "bp.work.celadon": {"coke_coal": 0.3}}
## the crowd's dress by role (godot/data/characters/godot_native_peoples.json: battered_isle, yonni)
const ROLE_DRESS := {"bp_rigger": ["battered_isle", "bp_kettle_hoist_rigger"], "bp_smith": ["battered_isle", "bp_crucible_nickel_smith"],
	"bp_collier": ["battered_isle", "bp_crucible_nickel_smith"], "bp_mariner": ["battered_isle", "bp_blockade_lugger_corsair"],
	"guard": ["battered_isle", "bp_blockade_lugger_corsair"], "bp_factor": ["battered_isle", "bp_nine_hull_syndic"],
	"bp_envoy": ["yonni", "sun_sabre_scabbard_envoy"], "bp_carter": ["battered_isle", "bp_kettle_hoist_rigger"],
	"bp_terrace": ["battered_isle", "bp_unmasked_rim_citizen"], "household": ["battered_isle", "bp_unmasked_rim_citizen"]}
const BOARDER_DRESS := [["eternian", "canal_gendarme"], ["eternian", "farport_guard"], ["eternian", "aux_arquebus_lancer"], ["eternian", "censor"]]
const GIVEN := {"exile": ["Sã-mò", "Kõ-lèn", "Mè-dò", "Hà-tõ", "Lò-sèu", "Dà-wen", "Pò-kì", "Nã-hè", "Tè-rõ", "Bè-sà", "Wò-lan", "Hè-mì", "Sèu-dà", "Kà-nò", "Tõ-hà", "Mì-sèu"],
	"creole": ["Kik-a", "Tamo", "Ruè", "Qbo", "Hanu", "Sel-i", "Pio", "Mak-ta", "Ulè", "Fen", "Daro", "Kèo"],
	"truce": ["Sfīra", "Kandē", "Lonī", "BornÄ", "IshÄ", "Tarē", "Varī", "MekÄ"]}
const SURNAMES := ["of the Bare Lintel", "Salt-Scar", "of the Nine Hulls", "Wash-Face", "of the Tuff Spring", "Crucible", "Hoist-Line", "of the Wrack Terrace",
	"Dark-Water", "Open-Letter", "Driftwood", "Kettle-Born"]

# ------------------------------------------------------------------------------------------------ state (Esper's names)
var laid: Dictionary = {}
var tune: Dictionary = {}
var gmeta: Dictionary = {}
var ground: RefCounted = null
var town: RefCounted = null
var crowd: Node3D = null
var places := {}
var place_ids: Array = []
var alias := {}                    # the tune's place id -> the lot's place id
var citizens: Array = []
var households: Array = []
var caravans: Array = []           # the ships (Esper's name, read by es_host)
var ships: Array = caravans
var ledger := {}
var money := {"treasury": 0.0, "opening": 0.0, "imported": 0.0, "exported": 0.0, "stolen": 0.0}
var metrics := {"population": 0, "homeless": 0, "route_failures": 0, "meals": 0, "drinks": 0, "purchases": 0, "work_hours": 0.0,
	"produced": 0.0, "caravan_arrivals": 0, "caravan_trades": 0, "caravan_departures": 0, "rigged": 0, "outdoor": 0, "embodied_hidden": 0,
	"box_npcs_vis": 0, "min_camel_sep": 1e9, "hoist_runs": 0, "hoist_goods_up": 0.0, "hoist_goods_down": 0.0, "hoist_riders": 0,
	"hoist_waits": 0, "porter_trips": 0, "cart_trips": 0, "min_cart_sep": 1e9, "cart_clips": 0}
var clock_min := 0.0
var climate: RefCounted = null
var _felt := {}
var _acc_embody := 0.0
var _slot_to_cit := {}
var dead_layer: Node3D = null
var live_fights := true
var fight: Node = null
var fight_party: Node3D = null
var _viewer := Vector3(INF, INF, INF)
var _in_frame := false
var _blend := {}
const BLEND_S := 1.4
var _pool_groups := {}
var _last_hour_bucket := -1
var _last_day_bucket := -1
var seed := 20261202
var goods: Array = []
var food: Array = []
var roles := {}                    # role id -> the tune's role
var lines := {}                    # line id -> the tune's trade line
var ships_view: Node3D = null      # bp_ships.gd: the ships, the cutter and the carts drawn
var landings_enabled := true

# ================================================================================================================ setup
func setup_simulation(p_town: RefCounted, p_ground: RefCounted, day: float, hour: float, p_crowd: Node3D) -> void:
	town = p_town
	ground = p_ground
	crowd = p_crowd
	footing = KTownFooting.new(town, ground) if town != null and ground != null else null
	var t := Time.get_ticks_msec()
	var tl: Variant = town.get("laid") if town != null else null
	laid = (tl as Dictionary).duplicate(true) if tl is Dictionary and not (tl as Dictionary).is_empty() else _load_json(DATA_DIR + "battered-port-laid.json")
	if not (tl is Dictionary) or (tl as Dictionary).is_empty():
		# standalone (no town): the systemic venues the town lays on load (bp_town.gd VENUE_LOTS) are laid here the same
		var have := {}
		for L_v: Variant in (laid.get("lots", []) as Array):
			have[str((L_v as Dictionary)["id"])] = true
		for V_v: Variant in ((load("res://battered_port/bp_town.gd") as GDScript).get_script_constant_map()["VENUE_LOTS"] as Array):
			if not have.has(str((V_v as Dictionary)["id"])):
				(laid["lots"] as Array).append((V_v as Dictionary).duplicate(true))
	tune = _load_json(DATA_DIR + "bp-sim.json")
	gmeta = ground.get("meta") if ground != null and ground.get("meta") is Dictionary else {}
	# (es_dead.gd lays its burial ground and pit out from the laid town's centre and its "river" gate: the rim's, away from
	# the Kettle; the Kettle's own centre is kept as kettle_v)
	kettle_v = Vector2(float((laid.get("centre", [0, 90]) as Array)[0]), float((laid.get("centre", [0, 90]) as Array)[1]))
	laid["centre"] = [-120.0, -560.0]
	laid["gates"] = [{"id": "bp.rim_gate", "role": "river", "x": -360.0, "z": -760.0}]
	goods = (tune.get("goods", []) as Array).duplicate()
	for g: String in PRICE:
		if not goods.has(g):
			goods.append(g)
	var econ: Dictionary = (tune.get("economies", [{}]) as Array)[0] if not (tune.get("economies", []) as Array).is_empty() else {}
	food = ((econ.get("meal", {}) as Dictionary).get("foods", ["sweet_potato", "taro", "fish", "wheat", "rice", "alecap"]) as Array).duplicate()
	for r_v: Variant in (tune.get("roles", []) as Array):
		roles[str((r_v as Dictionary)["id"])] = r_v
	for l_v: Variant in (tune.get("trades", []) as Array):
		lines[str((l_v as Dictionary)["id"])] = l_v
	climate = EsperClimate.new()
	metrics["climate_loaded"] = _load_climate()
	_build_nav()
	metrics["ms_nav"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	_register_places()
	_setup_hoists()
	_setup_band()
	_populate()
	_seed_stocks()
	_register_goods_as_items()
	_setup_carts()
	reset_ledger()
	dead_layer = EsDead.new()
	add_child(dead_layer)
	dead_layer.call("setup", self)
	legs = BpLegs.new(DATA_DIR + "battered-port-laid.json")
	for id: String in places:
		_take_ways(places[id])
	metrics["ms_people"] = Time.get_ticks_msec() - t
	ships_view = BpShips.new()
	add_child(ships_view)
	ships_view.call("setup", self)
	_configure_pool()
	t = Time.get_ticks_msec()
	clock_min = day * 1440.0 + hour * 60.0
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)
	_due_cursor = int(floor(clock_min / SLICE_MIN))
	for c_v: Variant in citizens:
		(c_v as Dictionary)["nt"] = clock_min
		_choose_task(c_v as Dictionary)
	for c_v: Variant in citizens:
		_arrive_now(c_v as Dictionary)
	metrics["ms_warm"] = Time.get_ticks_msec() - t
	_spawn_due_ships(true)
	_plan_raid_day(_last_day_bucket)
	_news_ready()
	metrics["population"] = citizens.size()


var kettle_v := Vector2(0, 90)


func _load_json(path: String) -> Dictionary:
	var txt := FileAccess.get_file_as_string(path)
	var d: Variant = JSON.parse_string(txt) if txt != "" else null
	return d if d is Dictionary else {}


## the air where the town stands: the battered-isle region's temperature (godot/data/battered-isle/temp.png, r * 255 - 90)
func _load_climate() -> bool:
	var meta := _load_json("res://data/battered-isle/meta.json")
	var img := Image.new()
	if meta.is_empty() or img.load("res://data/battered-isle/temp.png") != OK:
		climate.set("base_c", 24.0)
		return false
	var bx: Array = meta.get("box_px", [0, 0, 0, 0])
	var ix := clampi(int(round(SITE_PX.x - float(bx[0]))), 0, img.get_width() - 1)
	var iz := clampi(int(round(SITE_PX.y - float(bx[1]))), 0, img.get_height() - 1)
	climate.set("base_c", img.get_pixel(ix, iz).r * 255.0 - 90.0)
	climate.set("loaded", true)
	return true


func _h(a: int, b: int, c: int = 0) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ seed
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFFFF) / float(0xFFFFFF)


func height_at(x: float, z: float) -> float:
	return float(ground.call("height_at", x, z)) if ground != null else 0.0


## what is drawn there to stand on (KTownFooting); null where the sim runs without its town, on the plan and the bare ground
var footing: RefCounted = null


## the floor under somebody who is not in the crowd (a hero, the party, a fight), asked for every frame: remembered by the hand's
## width
func foot_y(x: float, z: float) -> float:
	if footing == null:
		return height_at(x, z)
	var q := Vector2(x, z).snappedf(0.05)
	if not _foot_y.has(q):
		if _foot_y.size() > 4000:
			_foot_y.clear()
		var near: float = town.call("floor_at", x, z)
		var y: float = footing.floor_at(q, near)
		# (none about the gallery's height, in the sea vault: the wharf's low part and the foot of the way to it lie deeper)
		_foot_y[q] = minf(y, footing.floor_at(q)) if y == near else y
	return _foot_y[q]


var _foot_y := {}


# ================================================================================================================ navigation
## nodes carry a tier ("rim", "cove", "stair", "tunnel"), a y where they are off the ground (NAN on it), the way they lie on;
## edges [j, cost, kind ("walk", "stair", "tunnel", "hoist:<i>")]
var nav_pts := PackedVector2Array()
var nav_y := PackedFloat32Array()
var nav_tier: Array = []
var nav_way := PackedInt32Array()
var nav_w := PackedFloat32Array()
var nav_adj: Array = []
var _nav_cell := {}
var _trees := {}
const TIER_OK := {"rim": ["rim"], "cove": ["cove", "tunnel"], "tunnel": ["tunnel", "cove"], "stair": ["stair"]}
const WALK_MEETS := 3.0            # m: how near a lane's end the end of a built walk is laid


func _nav_add(p: Vector2, tier: String, way: int, w: float, y: float = NAN, one: float = 1.5) -> int:
	var k := Vector2i(int(floor(p.x / 3.0)), int(floor(p.y / 3.0)))
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for i: int in _nav_cell.get(k + Vector2i(dx, dz), []):
				if str(nav_tier[i]) == tier and nav_pts[i].distance_squared_to(p) < one * one:
					return i
	nav_pts.append(p)
	nav_y.append(y)
	nav_tier.append(tier)
	nav_way.append(way)
	nav_w.append(w)
	nav_adj.append([])
	if not _nav_cell.has(k):
		_nav_cell[k] = []
	(_nav_cell[k] as Array).append(nav_pts.size() - 1)
	return nav_pts.size() - 1


func _nav_link(a: int, b: int, kind: String = "walk", cost: float = -1.0) -> void:
	if a == b or a < 0 or b < 0:
		return
	for e: Array in nav_adj[a]:
		if int(e[0]) == b:
			return
	var d: float = nav_pts[a].distance_to(nav_pts[b]) if cost < 0.0 else cost
	(nav_adj[a] as Array).append([b, d, kind])
	(nav_adj[b] as Array).append([a, d, kind])


## a way resampled every `step` metres along its length, its points linked in order. A built one (its floor's heights laid with it)
## keeps every corner: it is no wider than it must be, and what is beside it is water or a wall
func _nav_way(pts: Array, tier: String, way: int, w: float, step: float, ys: Array = []) -> Array:
	var ids: Array = []
	var P: Array = []
	for p_v: Variant in pts:
		P.append(Vector2(float((p_v as Array)[0]), float((p_v as Array)[1])))
	if P.size() < 2:
		return ids
	if not ys.is_empty():
		for i in range(P.size()):
			var n := maxi(1, ceili((P[i - 1] as Vector2).distance_to(P[i]) / step)) if i > 0 else 1
			for k in range(1, n + 1):
				var f := float(k) / n
				ids.append(_nav_add((P[maxi(i - 1, 0)] as Vector2).lerp(P[i], f), tier, way, w, lerpf(float(ys[maxi(i - 1, 0)]), float(ys[i]), f), 0.5))
		for i in range(ids.size() - 1):
			var d: float = nav_pts[ids[i]].distance_to(nav_pts[ids[i + 1]])
			var steep: bool = absf(nav_y[ids[i]] - nav_y[ids[i + 1]]) > STEEP * d       # (never, of a height that is not known)
			_nav_link(ids[i], ids[i + 1], "stair" if tier == "stair" or steep else ("tunnel" if tier == "tunnel" else "walk"), d * (STAIR_COST if tier == "stair" or steep else 1.0))
		return ids
	var acc := 0.0
	var next_at := 0.0
	for i in range(P.size() - 1):
		var a: Vector2 = P[i]
		var b: Vector2 = P[i + 1]
		var sl: float = a.distance_to(b)
		while next_at <= acc + sl + 1e-6:
			ids.append(_nav_add(a.lerp(b, (next_at - acc) / maxf(sl, 1e-6)), tier, way, w))
			next_at += step
		acc += sl
	var last := _nav_add(P[-1], tier, way, w)
	if ids.is_empty() or int(ids[-1]) != last:
		ids.append(last)
	for i in range(ids.size() - 1):
		_nav_link(ids[i], ids[i + 1])
	return ids


func _nearest_tier(p: Vector2, tiers: Array, not_id: int = -1, way_not: int = -9) -> int:
	var best := -1
	var bd := 1e18
	for i in range(nav_pts.size()):
		if i == not_id or not tiers.has(str(nav_tier[i])) or (way_not != -9 and nav_way[i] == way_not):
			continue
		var d: float = nav_pts[i].distance_squared_to(p)
		if d < bd:
			bd = d
			best = i
	return best


## the node that lies at a point, else the nearest to it
func _node_on(q: Vector2, tiers: Array) -> int:
	for i: int in _nav_cell.get(Vector2i((q / 3.0).floor()), []):
		if nav_pts[i].distance_squared_to(q) < 1e-4 and tiers.has(str(nav_tier[i])):
			return i
	return _nearest_tier(q, tiers)


func _build_nav() -> void:
	var wi := 0
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var cls: String = str(w.get("cls", ""))
		var tier: String = str(w.get("tier", "rim"))
		if cls == "stair":
			var ids := _nav_way(w["pts"], "stair", wi, float(w.get("w", 3.5)), 10.0, w.get("ys", []))
			_nav_link(int(ids[0]), _nearest_tier(nav_pts[int(ids[0])], ["rim"]), "walk")
			_nav_link(int(ids[-1]), _nearest_tier(nav_pts[int(ids[-1])], ["cove"]), "walk")
			if footing != null:
				for i: int in ids:
					nav_y[i] = NAN                    # (drawn on the cliff's ground, tens of metres off the plan's heights: `footing` knows)
		elif cls == "walk":
			# (built: the vault's quays, the causeways and stairs to the boom's towers. An end that comes to a lane is joined to it
			# there; one that does not is a branch's, on its walk already, or a door)
			var ids2 := _nav_way(w["pts"], "tunnel" if tier == "cave" else "cove", wi, float(w.get("w", 2.0)), 8.0, w["ys"])
			for e: int in [ids2[0], ids2[-1]]:
				var on := _nearest_tier(nav_pts[e], ["cove"], e, wi)
				if on >= 0 and nav_pts[e].distance_to(nav_pts[on]) < WALK_MEETS:
					_nav_link(e, on)
		else:
			_nav_way(w["pts"], "rim" if tier == "rim" else "cove", wi, float(w.get("w", 6.0)), 12.0)
		wi += 1
	# where two ways cross or meet: nodes of different ways within 8.5 m on one tier are joined
	var joins := 0
	for i in range(nav_pts.size()):
		var ti: String = str(nav_tier[i])
		if ti != "rim" and ti != "cove" or not is_nan(nav_y[i]):
			continue                              # (a built walk is met at its ends)
		var k := Vector2i(int(floor(nav_pts[i].x / 3.0)), int(floor(nav_pts[i].y / 3.0)))
		for dx in range(-3, 4):
			for dz in range(-3, 4):
				for j: int in _nav_cell.get(k + Vector2i(dx, dz), []):
					if j > i and str(nav_tier[j]) == ti and is_nan(nav_y[j]) and nav_way[j] != nav_way[i] and nav_pts[i].distance_to(nav_pts[j]) < 8.5:
						_nav_link(i, j)
						joins += 1
	metrics["nav_joins"] = joins
	# the hoists: a node on each one's platform and at its head, joined by the lift. From those, and from where its crew stand on the
	# quay before it, they go round to the streets by the laid ways: the bank, the cradle and the winding house stand on the straight lines
	var hi := 0
	for h: Dictionary in (laid.get("extras", {}) as Dictionary).get("hoists", []):
		var tp: Dictionary = h["top"]
		var board: Array = h["boardWay"]
		var up := _nav_way(board, "cove", -10 - hi, 2.0, 8.0, board.map(func(q: Array) -> float: return q[2]))
		var tn := _nav_add(Vector2(float(tp["x"]), float(tp["z"])), "rim", -20 - hi, 4.0, float(tp["y"]))
		_nav_link(up[0], tn, "hoist:%d" % hi, HOIST_COST_M)
		for way: Array in [[up[-1], [], "cove"], [-1, h["footWay"], "cove"], [tn, h["headWay"], "rim"]]:
			var at: int = way[0]
			for q: Array in way[1]:
				var on := _nav_add(Vector2(float(q[0]), float(q[1])), way[2], -10 - hi if way[2] == "cove" else -20 - hi, 2.0, NAN, 0.5)
				_nav_link(at, on, "walk")
				at = on
			_nav_link(at, _nearest_tier(nav_pts[at], [way[2]], at, nav_way[at]), "walk")
		hi += 1
	_bridge_components()
	metrics["nav_nodes"] = nav_pts.size()


## a way left apart from the rest of its tier (a lane end short of the street) is joined to the nearest of the main part
func _bridge_components() -> void:
	var comp := PackedInt32Array()
	comp.resize(nav_pts.size())
	comp.fill(-1)
	var sizes: Array = []
	for s in range(nav_pts.size()):
		if comp[s] >= 0:
			continue
		var cid := sizes.size()
		var q: Array = [s]
		comp[s] = cid
		var n := 0
		while not q.is_empty():
			var u: int = q.pop_back()
			n += 1
			for e: Array in nav_adj[u]:
				if comp[int(e[0])] < 0:
					comp[int(e[0])] = cid
					q.append(int(e[0]))
		sizes.append(n)
	var main := 0
	for c in range(sizes.size()):
		if int(sizes[c]) > int(sizes[main]):
			main = c
	var bridged := 0
	for c in range(sizes.size()):
		if c == main:
			continue
		var best_a := -1
		var best_b := -1
		var bd := 1e18
		for i in range(nav_pts.size()):
			if comp[i] != c:
				continue
			var ok_t: Array = TIER_OK.get(str(nav_tier[i]), [str(nav_tier[i])])
			for j in range(nav_pts.size()):
				if comp[j] != main or not ok_t.has(str(nav_tier[j])):
					continue
				var d: float = nav_pts[i].distance_squared_to(nav_pts[j])
				if d < bd:
					bd = d
					best_a = i
					best_b = j
		if best_a >= 0:
			_nav_link(best_a, best_b)
			bridged += 1
	metrics["nav_bridged"] = bridged


var _near_cache := {}


## the nearest node of a tier to a point (cached by the metre: doors, spots and beds come back again and again)
func nearest_nav(p: Vector2, tier: String = "rim") -> int:
	var key := "%d:%d:%s" % [int(round(p.x)), int(round(p.y)), tier]
	var hit: Variant = _near_cache.get(key)
	if hit != null:
		return int(hit)
	var n := _nearest_tier(p, TIER_OK.get(tier, [tier]))
	_near_cache[key] = n
	return n


## the shortest-path tree toward a node (Dijkstra on a binary heap), cached: next hop from every node
func _tree_to(t: int) -> PackedInt32Array:
	if _trees.has(t):
		return _trees[t]
	metrics["trees"] = int(metrics.get("trees", 0)) + 1
	var n := nav_pts.size()
	var dist := PackedFloat64Array()        # (64-bit: a float32 store would mark a fresh heap entry stale)
	dist.resize(n)
	dist.fill(INF)
	var nxt := PackedInt32Array()
	nxt.resize(n)
	nxt.fill(-1)
	dist[t] = 0.0
	nxt[t] = t
	var heap: Array = [[0.0, t]]
	while not heap.is_empty():
		var top: Array = _heap_pop(heap)
		var u: int = int(top[1])
		if float(top[0]) > dist[u]:
			continue
		for e: Array in nav_adj[u]:
			var v: int = int(e[0])
			var nd: float = float(top[0]) + float(e[1])
			if nd < dist[v]:
				dist[v] = nd
				nxt[v] = u
				_heap_push(heap, [nd, v])
	_trees[t] = nxt
	return nxt


const CART_HALF_W := 0.65


## does a cart's body (CART_HALF_W either side of its line, `lane` off the way's middle to its right) run into a lot
## along this line (`both`: going either way)
func _line_clips(pa: Vector2, pb: Vector2, both: bool = true, lane: float = 0.0) -> bool:
	var d: Vector2 = pb - pa
	var L: float = d.length()
	var u: Vector2 = Vector2(-d.y, d.x) / maxf(L, 1e-6)
	var n: int = maxi(1, int(ceil(L / 1.0)))
	var offs: Array = [lane - CART_HALF_W, lane, lane + CART_HALF_W]
	if both and lane != 0.0:
		offs.append_array([-lane - CART_HALF_W, -lane, -lane + CART_HALF_W])
	for k in range(n + 1):
		var q: Vector2 = pa.lerp(pb, float(k) / float(n))
		for o: float in offs:
			if building_clip_at(q + u * o):
				return true
	return false


var _narrow := {}


## the lane a cart keeps from one node to the next: to the right of the middle, or the middle itself where the way is no street
## or too tight between the lots for two (single file there)
func _lane_for(a: int, b: int) -> float:
	var key := Vector2i(a, b)
	if not _narrow.has(key):
		var street := nav_way[a] >= 0 and nav_way[b] >= 0
		_narrow[key] = CART_LANE if street and not _line_clips(nav_pts[a], nav_pts[b], false, CART_LANE) else 0.0
	return float(_narrow[key])


static func _right(d: Vector2) -> Vector2:
	return Vector2(-d.y, d.x).normalized()


var _cart_ends := {}


## where a cart turns off to a point and comes back from it: [the street node, the points from there on to it, is it a door, the side its
## carter goes round it by to turn it there]. At a store's door and a hoist's head (_take_ways) the last point is where the carter stops:
## as near as a cart fits. Anywhere else is on a street
func _cart_end(q: Vector2) -> Array:
	if not _cart_ends.has(q):
		var node := nearest_nav(q, "rim")
		_cart_ends[q] = [node, [] if node >= 0 and nav_pts[node].distance_to(q) < 0.01 else [q], false, 0.0]
	return _cart_ends[q]


## a cart's route on the rim's ways, from a to b: the nodes it goes by ([] when there is none)
func cart_route(a: Vector2, b: Vector2) -> Array:
	var u: int = _cart_end(a)[0]
	var last: int = _cart_end(b)[0]
	if u < 0 or last < 0 or _tree_to(last)[u] < 0:
		return []
	var out: Array = [u]
	while u != last:
		u = _tree_to(last)[u]
		out.append(u)
	return out


func _heap_push(h: Array, item: Array) -> void:
	h.append(item)
	var i := h.size() - 1
	while i > 0:
		var p := (i - 1) >> 1
		if float((h[p] as Array)[0]) <= float(item[0]):
			break
		h[i] = h[p]
		i = p
	h[i] = item


func _heap_pop(h: Array) -> Array:
	var top: Array = h[0]
	var last: Array = h.pop_back()
	if h.is_empty():
		return top
	var i := 0
	var n := h.size()
	while true:
		var l := 2 * i + 1
		if l >= n:
			break
		var r := l + 1
		var c := l if r >= n or float((h[l] as Array)[0]) <= float((h[r] as Array)[0]) else r
		if float((h[c] as Array)[0]) >= float(last[0]):
			break
		h[i] = h[c]
		i = c
	h[i] = last
	return top


func _edge_kind(a: int, b: int) -> String:
	for e: Array in nav_adj[a]:
		if int(e[0]) == b:
			return str(e[2])
	return "walk"


## a route from a (on tier ta) to b (on tier tb): {pts, ys, kinds (one a segment), tiers (one a point), ok}
func find_route(a: Vector2, b: Vector2, ta: String = "rim", tb: String = "rim", ya: float = NAN, yb: float = NAN) -> Dictionary:
	var na := nearest_nav(a, ta)
	var nb := nearest_nav(b, tb)
	var out := {"pts": [a], "ys": [ya], "kinds": ["walk"], "tiers": [ta], "ok": true}
	if na < 0 or nb < 0:
		metrics["route_failures"] += 1
		out["ok"] = false
		(out["pts"] as Array).append(b)
		(out["ys"] as Array).append(yb)
		(out["kinds"] as Array).append("walk")
		(out["tiers"] as Array).append(tb)
		return out
	var tree := _tree_to(nb)
	if tree[na] < 0:
		metrics["route_failures"] += 1
		out["ok"] = false
		(out["pts"] as Array).append(b)
		(out["ys"] as Array).append(yb)
		(out["kinds"] as Array).append("walk")
		(out["tiers"] as Array).append(tb)
		return out
	var mid: Array = _route_mid(na, nb, tree)
	(out["pts"] as Array).append_array(mid[0])
	(out["ys"] as Array).append_array(mid[1])
	(out["tiers"] as Array).append_array(mid[2])
	(out["kinds"] as Array).append_array(mid[3])
	(out["pts"] as Array).append(b)
	(out["ys"] as Array).append(yb)
	(out["kinds"] as Array).append("walk")
	(out["tiers"] as Array).append(tb)
	return out


## game minutes a walk between two places takes (es_dead.gd plans a funeral by it), door to door along the walker's own
## route: the stair at its slower pace, and for a hoist half a cycle's wait (the mean) and the ride. An estimate: no
## seat is booked. Cached by the pair, and worked out again if either door has moved (a landing's target, a body)
var _walk_cache := {}                # "<a>><b>" -> [door a, door b, minutes]
func _walk_min(a: String, b: String) -> float:
	if not places.has(a) or not places.has(b) or a == b:
		return 0.0
	var pa: Dictionary = places[a]
	var pb: Dictionary = places[b]
	var key := a + ">" + b
	var hit: Array = _walk_cache.get(key, [])
	if not hit.is_empty() and hit[0] == pa["door"] and hit[1] == pb["door"]:
		return float(hit[2])
	var r := find_route(pa["door"], pb["door"], str(pa["tier"]), str(pb["tier"]), float(pa["y"]), float(pb["y"]))
	var pts: Array = r["pts"]
	var kinds: Array = r["kinds"]
	var t := 0.0
	for i in range(1, pts.size()):
		var kind: String = str(kinds[i])
		if kind.begins_with("hoist:"):
			t += HOIST_CYCLE * 0.5 + HOIST_RIDE
		else:
			t += (pts[i - 1] as Vector2).distance_to(pts[i]) / (WALK_M_MIN * (STAIR_SLOW if kind == "stair" else 1.0))
	_walk_cache[key] = [pa["door"], pb["door"], t]
	return t


var _mids := {}
const ROUTE_TOL := 0.35            # a corner dropped from a route if the straight line passes within this of it


## the nodes of a route between two nav nodes [pts, ys, tiers, kinds, nodes], cached, with the corners that do not turn dropped
## (kept: where the kind of way or the tier changes, the stair's and the passage's heights, the hoists' ends)
func _route_mid(na: int, nb: int, tree: PackedInt32Array) -> Array:
	var key := na * 65536 + nb
	if _mids.has(key):
		return _mids[key]
	var P: Array = []
	var Y: Array = []
	var T: Array = []
	var K: Array = []
	var N: Array = []
	var u := na
	var prev := -1
	var guard := 0
	while guard < 20000:
		guard += 1
		N.append(u)
		P.append(nav_pts[u])
		Y.append(nav_y[u])
		T.append(str(nav_tier[u]))
		K.append("walk" if prev < 0 else _edge_kind(prev, u))
		if u == nb:
			break
		prev = u
		u = tree[u]
	var keep: Array = [0]
	var n := P.size()
	for i in range(1, n - 1):
		var must: bool = str(K[i]) != str(K[i + 1]) or str(T[i]) != str(T[i + 1]) or str(T[i]) != str(T[i - 1]) or not is_nan(float(Y[i])) or str(K[i]) != "walk"
		if not must:
			var a: Vector2 = P[int(keep[-1])]
			var c: Vector2 = P[i + 1]
			for j in range(int(keep[-1]) + 1, i + 1):
				if _seg_dist(P[j], a, c) > ROUTE_TOL:
					must = true
					break
		if must:
			keep.append(i)
	if n > 1:
		keep.append(n - 1)
	var out: Array = [[], [], [], [], []]
	for idx: int in keep:
		(out[0] as Array).append(P[idx])
		(out[1] as Array).append(Y[idx])
		(out[2] as Array).append(T[idx])
		(out[3] as Array).append(K[idx])
		(out[4] as Array).append(N[idx])
	_mids[key] = out
	return out


func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 1e-9:
		return p.distance_to(a)
	return p.distance_to(a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0))


# ================================================================================================================ places
func _add_place(id: String, spec: Dictionary) -> Dictionary:
	var p: Dictionary = {"id": id, "kind": spec.get("kind", "house"), "acts": spec.get("acts", []), "hours": spec.get("hours", [0, 24]),
		"posts": int(spec.get("posts", 0)), "workers": [], "residents": [], "beds": [], "rent_beds": int(spec.get("rent_beds", 0)),
		"outdoor": bool(spec.get("outdoor", false)), "shop": spec.get("shop", []), "recipe": spec.get("recipe", {}), "role": str(spec.get("role", "")),
		"store": bool(spec.get("store", false)), "stock": {}, "cash": 0.0, "door": Vector2.ZERO, "centre": Vector2.ZERO, "spots": [], "taken": {},
		"key": spec.get("key", ""), "tier": str(spec.get("tier", "rim")), "y": float(spec.get("y", NAN)), "name": str(spec.get("name", ""))}
	places[id] = p
	place_ids.append(id)
	return p


func _lot_door(L: Dictionary, out_m: float) -> Vector2:
	var ry: float = float(L.get("ry", 0.0))
	return Vector2(float(L["x"]) + sin(ry) * (float(L.get("d", 8.0)) * 0.5 + out_m), float(L["z"]) + cos(ry) * (float(L.get("d", 8.0)) * 0.5 + out_m))


func _lot_local(L: Dictionary, u: float, v: float) -> Vector2:
	var ry: float = float(L.get("ry", 0.0))
	return Vector2(float(L["x"]) + u * cos(ry) + v * sin(ry), float(L["z"]) - u * sin(ry) + v * cos(ry))


var _lot_grid := {}               # 20 m cells -> lots (the cart clip check)


func _register_places() -> void:
	var tp_by_lot := {}
	for tp_v: Variant in (tune.get("places", []) as Array):
		var tp: Dictionary = tp_v
		var on: Variant = tp.get("on", null)
		if on is Dictionary and float((on as Dictionary).get("d", 99.0)) <= 30.0 and not str(tp["id"]).begins_with("bp.home."):
			tp_by_lot[str((on as Dictionary)["lot"])] = tp
	var recipes := {}
	for tp_v: Variant in (tune.get("places", []) as Array):
		if (tp_v as Dictionary).has("recipe"):
			recipes[str((tp_v as Dictionary)["id"])] = (tp_v as Dictionary)["recipe"]
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var key: String = str(L["key"])
		var spec: Dictionary = (LOT_KIND.get(str(L.get("kind", "")), LOT_KIND["dwelling-single"]) as Dictionary).duplicate(true)
		spec["key"] = key
		spec["tier"] = "cove" if str(L.get("tier", "rim")) == "cove" else "rim"
		spec["name"] = str(L.get("role", "")) if L.get("role", null) != null else ""
		if L.has("doorY") or str(L.get("district", "")) == "D7":
			spec["y"] = float(L.get("doorY", L.get("y", 3.2)))       # (up a stair or in the vault: the height of its floor)
		if str(spec.get("shop", "")) == "food":
			spec["shop"] = food.duplicate()
		elif not (spec.get("shop", []) is Array):
			spec["shop"] = []
		var rk: String = str(KEY_RECIPE.get(key, "bp.work.terrace" if str(L.get("kind", "")) == "agriculture" else ""))
		if rk != "" and recipes.has(rk) and str(spec["kind"]) in ["works", "terrace", "harbor"]:
			var R: Dictionary = recipes[rk]
			var full: float = 4.0 if str(spec["kind"]) == "terrace" else 6.0
			spec["recipe"] = {"in": (RECIPE_IN.get(rk, {}) as Dictionary).duplicate(), "out": R.get("out", []), "per_hour": float(R.get("rate", 1.0)) * float(spec.get("posts", 4)) / full, "of": rk}
			spec["role"] = str(RECIPE_ROLE.get(rk, spec.get("role", "")))
			if str(spec["kind"]) == "harbor":
				spec["kind"] = "works"
				spec["outdoor"] = true
		if key == "et_granary" or key == "et_warehouse":
			spec["kind"] = "store"
			spec["store"] = true
			spec["role"] = "bp_rigger" if spec["tier"] == "cove" else "bp_factor"
		if key == "et_market_hall":
			spec = {"kind": "market", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [6, 22], "posts": 8, "outdoor": true, "role": "bp_factor",
				"shop": food + ["tea", "sail_hemp"], "key": key, "tier": spec["tier"], "name": spec["name"]}
		if key == "et_inn":
			spec["rent_beds"] = 8
			spec["acts"] = ["SLEEP", "EAT", "DRINK", "SOCIALIZE", "WORK"]
		if key == "et_mushroom_cellar":
			spec["outdoor"] = false                  # (its beds are down inside it, by lamplight)
		if key == "et_barracks" or key == "et_wall_tower" or key == "et_gate":
			spec["kind"] = "guard"
			spec["role"] = "guard"
			spec["acts"] = ["WORK"]
			spec["posts"] = 8
			spec["hours"] = [0, 24]
		var p := _add_place(str(L["id"]), spec)
		p["door"] = _lot_door(L, 1.2) if not L.has("door") else Vector2(float(L["door"][0]), float(L["door"][1]))
		p["centre"] = Vector2(float(L["x"]), float(L["z"]))
		p["lot"] = L
		# the tune's place on this lot: its name, store, recipe and the role's posts
		if tp_by_lot.has(str(L["id"])):
			var tp: Dictionary = tp_by_lot[str(L["id"])]
			alias[str(tp["id"])] = str(L["id"])
			p["name"] = str(tp.get("name", p["name"]))
			p["bp"] = str(tp["id"])
			var st: Variant = tp.get("store", null)
			if st is Dictionary:
				p["store"] = true
				p["cap"] = float((st as Dictionary).get("cap", 4000))
				p["open_stock"] = ((st as Dictionary).get("stock", {}) as Dictionary).duplicate()
			if tp.has("recipe") and (p["recipe"] as Dictionary).is_empty():
				var R2: Dictionary = tp["recipe"]
				p["recipe"] = {"in": (RECIPE_IN.get(str(tp["id"]), {}) as Dictionary).duplicate(), "out": R2.get("out", []), "per_hour": float(R2.get("rate", 1.0)), "of": str(tp["id"])}
			match str(tp.get("kind", "")):
				"harbor":
					p["kind"] = "harbor"
					p["outdoor"] = true
					p["role"] = "bp_rigger"
					p["acts"] = ["WORK", "SOCIALIZE"]
					p["hours"] = [0, 24]
				"market":
					p["kind"] = "market"
				"civic":
					p["kind"] = "civic"
					p["role"] = "bp_envoy"
					p["acts"] = ["WORK", "SOCIALIZE", "BUY"]
		var people: int = int(L.get("people", 0))
		var bw: float = float(L.get("w", 8.0)) * 0.36
		var bd: float = float(L.get("d", 8.0)) * 0.36
		var nb: int = people + int(p["rent_beds"])
		for b in range(nb):
			var u: float = -bw + 2.0 * bw * fposmod(float(b) * 0.618, 1.0)
			var v: float = -bd + 2.0 * bd * float(b % 5) / 4.0
			(p["beds"] as Array).append(_lot_local(L, u, v))
		# spots: an open place's within its ground; a hall's on the apron before its door; inside otherwise
		var outdoor: bool = bool(p["outdoor"])
		var hall_apron: bool = str(p["kind"]) in ["market", "civic"]
		for s in range(maxi(4, int(p["posts"]) + 4)):
			var u2: float = (fposmod(float(s) * 0.754, 1.0) - 0.5) * float(L.get("w", 8.0)) * (0.8 if outdoor and not hall_apron else 0.5)
			var v2: float = (fposmod(float(s) * 0.381, 1.0) - 0.5) * float(L.get("d", 8.0)) * (0.8 if outdoor and not hall_apron else 0.5)
			if hall_apron:
				v2 = float(L.get("d", 8.0)) * 0.5 + 2.0 + fposmod(float(s) * 0.381, 1.0) * 5.0
			(p["spots"] as Array).append(_lot_local(L, u2, v2))
		var gk := Vector2i(int(floor(float(L["x"]) / 20.0)), int(floor(float(L["z"]) / 20.0)))
		for dx in range(-2, 3):
			for dz in range(-2, 3):
				var kk := gk + Vector2i(dx, dz)
				if not _lot_grid.has(kk):
					_lot_grid[kk] = []
				(_lot_grid[kk] as Array).append(L)
	# the roles' posts (bp-sim.json): at least as many hands at each post as the tune names
	for r_v: Variant in roles.values():
		for ps_v: Variant in ((r_v as Dictionary).get("posts", []) as Array):
			var pid: String = str(alias.get(str((ps_v as Dictionary)["place"]), ""))
			if pid != "" and places.has(pid):
				var p2: Dictionary = places[pid]
				p2["posts"] = maxi(int(p2["posts"]), int((ps_v as Dictionary).get("actors", 0)))
				p2["role"] = str((r_v as Dictionary)["id"])
				if not (p2["acts"] as Array).has("WORK"):
					(p2["acts"] as Array).append("WORK")
	_quay_id = str(alias.get("bp.stop.kettle", ""))
	_vault_id = str(alias.get("bp.wh.vault", ""))
	_rimwh_id = str(alias.get("bp.wh.rim", ""))
	_granary_id = str(alias.get("bp.wh.granary", ""))
	if _quay_id != "":
		(places[_quay_id] as Dictionary)["store"] = true
	# a landing's places: the target (the guards' line) and the hoist crews' line
	for id2: String in ["bp.raid.target", "bp.raid.wall"]:
		var rp := _add_place(id2, {"kind": "raid", "acts": [], "hours": [0, 24], "outdoor": true, "tier": "cove"})
		rp["door"] = Vector2(0, -130)
		rp["centre"] = rp["door"]


var _quay_id := ""
var _vault_id := ""
var _rimwh_id := ""
var _granary_id := ""


## is a point inside a lot's footprint (less a margin): the carts' clip check
func building_clip_at(p: Vector2, margin: float = 0.3) -> bool:
	return building_clip_lot(p, margin) != ""


## the id of the lot whose box (less `margin`) holds p, or "" (cart_audit counts its clips by lot)
func building_clip_lot(p: Vector2, margin: float = 0.3) -> String:
	var k := Vector2i(int(floor(p.x / 20.0)), int(floor(p.y / 20.0)))
	for L_v: Variant in _lot_grid.get(k, []):
		var L: Dictionary = L_v
		var ry: float = float(L.get("ry", 0.0))
		var dx: float = p.x - float(L["x"])
		var dz: float = p.y - float(L["z"])
		var u: float = dx * cos(ry) - dz * sin(ry)
		var v: float = dx * sin(ry) + dz * cos(ry)
		if absf(u) < float(L.get("w", 8.0)) * 0.5 - margin and absf(v) < float(L.get("d", 8.0)) * 0.5 - margin:
			return str(L.get("id", "?"))
	return ""


# ================================================================================================================ the hoists
var hoists: Array = []
var _hoist_seats := {}            # "<hoist>:<slot>:<dir>" -> riders booked


func _setup_hoists() -> void:
	var hi := 0
	for h: Dictionary in (laid.get("extras", {}) as Dictionary).get("hoists", []):
		var b := Vector2(float((h["bottom"] as Dictionary)["x"]), float((h["bottom"] as Dictionary)["z"]))
		var t := Vector2(float((h["top"] as Dictionary)["x"]), float((h["top"] as Dictionary)["z"]))
		var foot := _add_place("bp.hoist.%d.foot" % hi, {"kind": "hoist", "acts": ["WORK"], "hours": [0, 24], "posts": 3, "outdoor": true, "role": "bp_rigger", "tier": "cove", "name": str(h.get("name", "a hoist")) + " (foot)"})
		foot["door"] = b + Vector2(0, 6)
		foot["centre"] = b
		for s in range(6):
			(foot["spots"] as Array).append(b + Vector2(-5.0 + 2.0 * s, 7.0 + 1.2 * float(s % 2)))
		var top := _add_place("bp.hoist.%d.top" % hi, {"kind": "hoist", "acts": ["WORK"], "hours": [0, 24], "posts": 2, "outdoor": true, "role": "bp_rigger", "tier": "rim", "name": str(h.get("name", "a hoist")) + " (head)"})
		top["door"] = t + Vector2(0, -6)
		top["centre"] = t
		top["store"] = false
		for s in range(4):
			(top["spots"] as Array).append(t + Vector2(-3.0 + 2.0 * s, -7.0))
		# (its bed as it is drawn, from `from` at the platform to `to` at the head: `bed`, its heights at even steps; `deck`, the platform's;
		# `ride`: what stands for its node in the path of who begins to ride there, below -1)
		var from := float((h["lift"] as Dictionary)["z"])
		var bed := PackedFloat32Array([3.8, float((h["top"] as Dictionary)["y"])])
		var deck := 3.8
		if town != null:
			var drawn: Dictionary = (town.get("hoist_recs") as Array)[hi]
			bed = PackedFloat32Array((drawn["prof"] as Array).map(func(q: Array) -> float: return q[1]))
			deck = (drawn["cradle"] as Vector3).y
		hoists.append({"i": hi, "id": str(h.get("id", "hoist_%d" % hi)), "name": str(h.get("name", "")), "bottom": b, "top": t, "y0": 3.8,
			"y1": float((h["top"] as Dictionary).get("y", 110.0)), "foot": foot["id"], "head": top["id"], "phase": float(hi) * 0.9, "next": 0.0,
			"flight": [], "runs": 0, "from": from, "to": t.y, "bed": bed, "deck": deck, "ride": -10 - hi, "in": signf(float(h["boardWay"][0][0]) - b.x)})
		hi += 1


## a hoist's people stand in file on its platform, and on its bed below the head, till the cradle goes, and ride in file: who goes up on
## the one side of the bed's middle, who goes down on the other, all between its chains. Who comes while the cradle before theirs still
## waits, full, stands beside that one's file and rides so, between a chain and a rail: every other cradle's nearer to the chain
const FILE_M := 0.4               # m from one to the next (those of the second file stand in the gaps of the others)
const FILE_SIDE := [0.27, 0.85, 1.32]   # m off the middle


## the n-th place of a hoist's file going up or down, at its head or on its platform (where who comes to board does not cross it)
func _in_file(h: Dictionary, n: int, up: bool, head: bool, lane := 0) -> Vector2:
	return Vector2((h["bottom"] as Vector2).x + float(h["in"]) * float(FILE_SIDE[lane]) * (-1.0 if up else 1.0), (float(h["to"]) + 0.8 if head else float(h["from"]) + 1.0) + FILE_M * (n + lane % 2 * 0.5))


## how high a hoist's platform or its bed is at z
func _bed_y(h: Dictionary, z: float) -> float:
	var bed: PackedFloat32Array = h["bed"]
	var at := clampf((z - float(h["from"])) / (float(h["to"]) - float(h["from"])), 0.0, 1.0) * (bed.size() - 1)
	var i := mini(int(at), bed.size() - 2)
	var y := lerpf(bed[i], bed[i + 1], at - i)
	return maxf(y, h["deck"]) if z > float(h["from"]) - 5.0 else y


## the next cradle somebody can board who comes to a hoist at `at` at time t: [when it goes, where they wait for it (a seat booked), where
## they are when it is there]
func _hoist_board(h: Dictionary, at: Vector2, t: float, up: bool, speed: float) -> Array:
	var slot: int = int(ceil((t - float(h["phase"])) / HOIST_CYCLE - 1e-6))
	var full := false
	for k in range(40):
		var goes: float = float(h["phase"]) + float(slot + k) * HOIST_CYCLE
		var key := "%d:%d:%s" % [h["i"], slot + k, "u" if up else "d"]
		var n: int = int(_hoist_seats.get(key, 0))
		full = full or n >= HOIST_PEOPLE
		var lane := 0 if t + at.distance_to(_in_file(h, n, up, not up)) / speed >= goes - HOIST_CYCLE else 1 + posmod(slot + k, 2)
		var wait := _in_file(h, n, up, not up, lane)
		if n < HOIST_PEOPLE and t + at.distance_to(wait) / speed <= goes:
			_hoist_seats[key] = n + 1
			if full:
				metrics["hoist_waits"] += 1
			metrics["hoist_riders"] += 1
			return [goes, wait, _in_file(h, n, up, up, lane)]
	return [t + 40.0 * HOIST_CYCLE, _in_file(h, 0, up, not up), _in_file(h, 0, up, up)]


## the goods' runs: each cycle one cradle lifts the quay's goods bound for the rim and one lowers the ships' outbound
func _tick_hoists() -> void:
	if _quay_id == "":
		return
	var quay: Dictionary = places[_quay_id]
	for h_v: Variant in hoists:
		var h: Dictionary = h_v
		# (the cradles in flight land their loads)
		var keep: Array = []
		for f_v: Variant in (h["flight"] as Array):
			var f: Dictionary = f_v
			if clock_min < float(f["t_arr"]):
				keep.append(f)
				continue
			var head: Dictionary = places[h["head"]]
			for g: String in (f["up"] as Dictionary):
				(head["stock"] as Dictionary)[g] = float((head["stock"] as Dictionary).get(g, 0.0)) + float((f["up"] as Dictionary)[g])
			for g2: String in (f["down"] as Dictionary):
				(quay["stock"] as Dictionary)[g2] = float((quay["stock"] as Dictionary).get(g2, 0.0)) + float((f["down"] as Dictionary)[g2])
		h["flight"] = keep
		if float(h["next"]) <= 0.0:
			h["next"] = float(h["phase"]) + ceil((clock_min - float(h["phase"])) / HOIST_CYCLE) * HOIST_CYCLE
		while clock_min >= float(h["next"]):
			var t0: float = float(h["next"])
			h["next"] = t0 + HOIST_CYCLE
			if not _crew_at(str(h["foot"])):
				continue
			var up := {}
			var room := HOIST_GOODS
			var reserved := _reserved_at(_quay_id)
			for g: String in goods:
				var avail: float = float((quay["stock"] as Dictionary).get(g, 0.0)) - float(reserved.get(g, 0.0))
				if avail < 1.0 or room <= 0.0:
					continue
				var q: float = minf(avail, room)
				(quay["stock"] as Dictionary)[g] = float((quay["stock"] as Dictionary)[g]) - q
				up[g] = q
				room -= q
			var down := {}
			var head2: Dictionary = places[h["head"]]
			var room2 := HOIST_GOODS
			for g: String in down_orders.keys():
				var q2: float = minf(minf(float(down_orders[g]), float((head2["stock"] as Dictionary).get(g, 0.0))), room2)
				if q2 < 0.5:
					continue
				(head2["stock"] as Dictionary)[g] = float((head2["stock"] as Dictionary)[g]) - q2
				down_orders[g] = float(down_orders[g]) - q2
				down[g] = q2
				room2 -= q2
			if up.is_empty() and down.is_empty():
				continue
			(h["flight"] as Array).append({"t0": t0, "t_arr": t0 + HOIST_RIDE, "up": up, "down": down})
			h["runs"] = int(h["runs"]) + 1
			metrics["hoist_runs"] += 1
			for g: String in up:
				metrics["hoist_goods_up"] = float(metrics["hoist_goods_up"]) + float(up[g])
			for g: String in down:
				metrics["hoist_goods_down"] = float(metrics["hoist_goods_down"]) + float(down[g])


func _crew_at(pid: String) -> bool:
	for cid: Variant in ((places[pid] as Dictionary)["workers"] as Array):
		var c: Dictionary = _cit(str(cid))
		if not c.is_empty() and str(c["act"]) in ["WORK", "LOAD", "UNLOAD"] and clock_min >= float(c["t1"]) and str(c["place"]) == pid:
			return true
	return false


## where a hoist's cradle is now (for drawing): [{pos, y, up}]
func hoist_cradles(hi: int) -> Array:
	var h: Dictionary = hoists[hi]
	var f: float = fposmod(clock_min - float(h["phase"]), HOIST_CYCLE) / HOIST_RIDE
	var k: float = clampf(f, 0.0, 1.0)
	var b: Vector2 = h["bottom"]
	var t: Vector2 = h["top"]
	return [{"pos": b.lerp(t, k), "y": lerpf(float(h["y0"]), float(h["y1"]), k), "up": true}, {"pos": t.lerp(b, k), "y": lerpf(float(h["y1"]), float(h["y0"]), k), "up": false}]


# ================================================================================================================ people
func _populate() -> void:
	# the posts: every work place's hands, nearest first
	var open_posts := {}
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if int(p["posts"]) > 0 and str(p["role"]) != "":
			open_posts[id] = int(p["posts"])
	var ci := 0
	var census_people := 0
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if not p.has("lot"):
			continue
		var L: Dictionary = p["lot"]
		var n: int = int(L.get("people", 0))
		census_people += n
		if n <= 0:
			continue
		var nh: int = maxi(1, int(L.get("households", 1)))
		var per: int = maxi(1, int(ceil(float(n) / float(nh))))
		var barracks: bool = str(p["kind"]) == "guard"
		var k := 0
		var hh: Dictionary = {}
		for m in range(n):
			if m % per == 0:
				var hix: int = households.size()
				hh = {"id": "hh.%d" % hix, "home": id, "members": [], "pantry": {}, "purse": 30.0 + 50.0 * _h(hix, 7), "surname": SURNAMES[hix % SURNAMES.size()]}
				households.append(hh)
				k = 0
			var age := "adult"
			if not barracks and k >= 2:
				age = "child" if _h(ci, 1) < 0.42 else ("elder" if _h(ci, 2) < 0.2 else "adult")
			var cohort: String = "exile" if _h(ci, 3) < 0.62 else ("creole" if _h(ci, 3) < 0.9 else "truce")
			var c := _new_citizen(ci, id, hh, age, cohort)
			if barracks and age == "adult":
				c["role"] = "guard"
				c["group"] = "guard"
				c["work"] = id
				c["shift"] = "night" if ci % 2 == 1 else "day"
				(p["workers"] as Array).append(c["id"])
			citizens.append(c)
			(hh["members"] as Array).append(c["id"])
			ci += 1
			k += 1
	metrics["census_people"] = census_people
	# the pantries: a household's stores (bp-sim.json homeStore: about two weeks of staples for five)
	for hh_v: Variant in households:
		var hh: Dictionary = hh_v
		var m: float = float((hh["members"] as Array).size()) / 5.0
		hh["pantry"] = {"sweet_potato": 24.0 * m, "fish": 18.0 * m, "wheat": 14.0 * m, "rice": 12.0 * m}
	# the adults to their posts, the nearest open one (a climb down the cliff counts 300 m against it)
	var post_ids: Array = open_posts.keys()
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["age"]) != "adult" or str(c["role"]) == "guard":
			continue
		var hp: Dictionary = places[c["home"]]
		var best := ""
		var bd := 1e18
		for pid: String in post_ids:
			if int(open_posts[pid]) <= 0:
				continue
			var q: Dictionary = places[pid]
			var d: float = (q["door"] as Vector2).distance_to(hp["door"]) + (300.0 if str(q["tier"]) != str(hp["tier"]) else 0.0)
			if d < bd:
				bd = d
				best = pid
		if best == "":
			# no post left: one in nine keeps the Ring's watch, the rest keep house
			if _h(int(c["seed"]), 4) < 0.11:
				c["role"] = "guard"
				c["group"] = "guard"
				c["work"] = _guard_post(int(c["seed"]), str(hp["tier"]))
				c["shift"] = "night" if int(c["seed"]) % 2 == 1 else "day"
				if str(c["work"]) != "":
					((places[c["work"]] as Dictionary)["workers"] as Array).append(c["id"])
			continue
		open_posts[best] = int(open_posts[best]) - 1
		c["work"] = best
		c["role"] = str((places[best] as Dictionary)["role"])
		if c["role"] == "guard":
			c["group"] = "guard"
		if c["role"] == "bp_rigger" or c["role"] == "guard":
			c["shift"] = "night" if int(c["seed"]) % 3 == 0 else "day"
		((places[best] as Dictionary)["workers"] as Array).append(c["id"])
	# the Ring's captain: a guard of the quay (talk_index_for, get_talk_actions: hero "rigo")
	var cap := -1
	for i in range(citizens.size()):
		var c2: Dictionary = citizens[i]
		if str(c2["role"]) == "guard" and str((places[c2["home"]] as Dictionary)["tier"]) == "cove":
			cap = i
			break
	if cap >= 0:
		var cc: Dictionary = citizens[cap]
		cc["name"] = "Captain Dò-wen Salt-Scar"
		cc["title"] = "captain"
		cc["hero"] = "rigo"
		cc["shift"] = "day"
		var qp: String = _quay_id if _quay_id != "" else str(cc["work"])
		((places[cc["work"]] as Dictionary)["workers"] as Array).erase(cc["id"])
		cc["work"] = qp
		((places[qp] as Dictionary)["workers"] as Array).append(cc["id"])
	metrics["households"] = households.size()


func _new_citizen(ci: int, home: String, hh: Dictionary, age: String, cohort: String) -> Dictionary:
	var p: Dictionary = places[home]
	var bed_i: int = (p["residents"] as Array).size()
	var beds: Array = p["beds"]
	var people := "yonni" if cohort == "truce" else "battered_isle"
	var c := {"id": "bp.cit.%d" % ci, "idx": ci, "home": home, "hh": hh["id"], "bed": beds[bed_i] if bed_i < beds.size() else p["door"],
		"age": age, "cohort": cohort, "people": people, "tier": "", "body": "mpfb_male" if _h(ci, 9) < 0.5 else "mpfb_female", "role": "household",
		"group": "town", "work": "", "shift": "day", "needs": {"eat": 0.6 + 0.4 * _h(ci, 21), "drink": 0.7 + 0.3 * _h(ci, 22), "sleep": 0.6, "social": 0.5 + 0.5 * _h(ci, 23), "rest": 0.7},
		"nt": 0.0, "act": "IDLE", "place": home, "spot": p["door"], "pos": p["door"], "path": [], "ts": PackedFloat32Array(), "ys": [], "ptiers": [],
		"on": PackedInt32Array(), "in": PackedByteArray(), "end": {}, "t0": 0.0, "t1": 0.0, "task_end": 0.0, "name": _given_name(ci, cohort) + " " + str(hh["surname"]), "seed": ci, "heat": 0.0, "exposure": "home",
		"load": {}, "disposition": 50.0}
	(p["residents"] as Array).append(c["id"])
	if bed_i >= beds.size():
		metrics["homeless"] += 1
	return c


func _given_name(ci: int, cohort: String) -> String:
	var list: Array = GIVEN.get(cohort, GIVEN["exile"])
	return str(list[int(_h(ci, 17) * list.size()) % list.size()])


func _guard_post(i: int, tier: String) -> String:
	var posts: Array = []
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if str(p["kind"]) == "guard" and str(p["tier"]) == tier:
			posts.append(id)
	if posts.is_empty():
		for id: String in place_ids:
			if str((places[id] as Dictionary)["kind"]) == "guard":
				posts.append(id)
	return posts[i % posts.size()] if not posts.is_empty() else ""


func _cit(id: String) -> Dictionary:
	var i: int = int(id.get_slice(".", 2)) if id.begins_with("bp.cit.") else -1
	if i >= 0 and i < citizens.size():
		return citizens[i]
	return {}


func _hh(c: Dictionary) -> Dictionary:
	return households[int(str(c["hh"]).get_slice(".", 1))]


# ================================================================================================================ the day
func _hour_of(t: float) -> float:
	return fposmod(t / 60.0, 24.0)


func _in_window(h: float, w: Array) -> bool:
	if float(w[1]) > 24.0:
		return h >= float(w[0]) or h < float(w[1]) - 24.0
	return h >= float(w[0]) and h < float(w[1])


## the role's working hours now (the tune's schedule: the hours its work activity holds), split by the noon meal
func _work_window(c: Dictionary) -> Array:
	var role: String = str(c["role"])
	if role == "guard" or role == "bp_rigger":
		return [6.0, 18.0] if str(c.get("shift", "day")) != "night" else [18.0, 30.0]
	var R: Dictionary = roles.get(role, {})
	var h := _hour_of(clock_min)
	if R.is_empty():
		var w: Array = (places[c["work"]] as Dictionary)["hours"] if str(c["work"]) != "" else [8, 17]
		return w
	var act: String = str(R.get("work", "WORK"))
	var sched: Array = R.get("sched", [])
	var hi: int = int(h)
	if hi < sched.size() and str(sched[hi]) == act:
		var a := hi
		while a > 0 and str(sched[a - 1]) == act:
			a -= 1
		var b := hi
		while b < 23 and str(sched[b + 1]) == act:
			b += 1
		return [float(a), float(b + 1)]
	return [0.0, 0.0]


func _sched_act(c: Dictionary) -> String:
	var R: Dictionary = roles.get(str(c["role"]), {})
	var sched: Array = R.get("sched", [])
	var hi: int = int(_hour_of(clock_min))
	return str(sched[hi]) if hi < sched.size() else ""


func _needs_now(c: Dictionary) -> void:
	var dt: float = clock_min - float(c.get("nt", clock_min))
	if dt <= 0.0:
		return
	var n: Dictionary = c["needs"]
	for k: String in NEED_KEYS:
		n[k] = maxf(0.0, float(n[k]) - float(DECAY[k]) * dt)
	c["nt"] = clock_min


func _choose_task(c: Dictionary) -> void:
	_needs_now(c)
	if bool(c.get("dead", false)):
		_assign(c, str(c["home"]), "DEAD", 1.0e7)
		return
	if _raid_task(c):
		return
	if dead_layer != null and bool(dead_layer.call("task", c)):
		return
	if _heat_task(c):
		return
	var h := _hour_of(clock_min)
	var n: Dictionary = c["needs"]
	var hh: Dictionary = _hh(c)
	var role: String = str(c["role"])
	var night_role: bool = (role == "guard" or role == "bp_rigger") and str(c.get("shift", "day")) == "night"
	var night: bool = h >= 22.0 or h < 6.0
	var at_work: bool = str(c["age"]) == "adult" and str(c["work"]) != "" and _in_window(h, _work_window(c))
	var dest := ""
	var act := "IDLE"
	var dur := 30.0
	if night and not (night_role and at_work):
		dest = str(c["home"])
		act = "SLEEP"
		dur = minf(60.0 * fposmod(6.0 - h, 24.0) + 5.0, 480.0)
	elif night_role and not at_work and h >= 7.0 and h < 15.0:
		dest = str(c["home"])
		act = "SLEEP"             # the night watch sleeps the morning
		dur = minf(60.0 * (15.0 - h) + 5.0, 480.0)
	elif float(n["drink"]) < 0.35:
		dest = _nearest_with("DRINK", c, str(c["home"]))
		act = "DRINK"
		dur = 5.0
	elif float(n["eat"]) < 0.35 or (_sched_act(c) == "EAT" and float(n["eat"]) < 0.75):
		dest = str(c["home"])
		act = "EAT"
		dur = 25.0
		var food_in := 0.0
		for g: String in food:
			food_in += float((hh["pantry"] as Dictionary).get(g, 0.0))
		if food_in < MEAL:
			dest = _nearest_food_shop(c)
			act = "BUY"
			dur = 10.0
			if dest == "":
				dest = str(c["home"])
				act = "DOLE"
				dur = 5.0
	elif at_work:
		dest = str(c["work"])
		act = "WORK"
		dur = 60.0
		var job := _porter_job(c) if role == "bp_rigger" else {}
		if not job.is_empty():
			dest = str(job["place"])
			act = str(job["act"])
			dur = float(job["dur"])
	elif _sched_act(c) == "TRADE" and str(c["age"]) == "adult" and float(n["social"]) < 0.8:
		dest = _nearest_with("BUY", c, "") if _h(int(c["seed"]), int(clock_min / 60.0)) < 0.5 else _nearest_with("SOCIALIZE", c, "")
		act = "SOCIALIZE"
		dur = 40.0
	elif float(n["social"]) < 0.45:
		dest = _nearest_with("SOCIALIZE", c, "")
		act = "SOCIALIZE"
		dur = 35.0
	elif str(c["age"]) == "child" and h >= 7.0 and h < 18.0:
		dest = _nearest_with("SOCIALIZE", c, "")
		act = "PLAY"
		dur = 40.0
	else:
		dest = str(c["home"])
		act = "RELAX"
		dur = 45.0
	if dest == "" or not places.has(dest):
		dest = str(c["home"])
	# (under a landing's bell nobody goes down to the quay who has no business there)
	if alarm and str((places[dest] as Dictionary)["tier"]) == "cove" and dest != str(c["home"]) and act != "WORK":
		dest = str(c["home"])
		act = "RELAX"
	_assign(c, dest, act, dur)


## the nearest open place for an activity, on the citizen's own tier first (the climb counts 300 m against the other)
func _nearest_with(act: String, c: Dictionary, fallback: String) -> String:
	var best := fallback
	var hp: Dictionary = places[str(c["place"])] if places.has(str(c["place"])) else places[c["home"]]
	var from: Vector2 = c["spot"]
	var tier: String = str(hp["tier"])
	var bd := 1e18 if fallback == "" else ((places[fallback] as Dictionary)["door"] as Vector2).distance_to(from) + (300.0 if str((places[fallback] as Dictionary)["tier"]) != tier else 0.0)
	var h := _hour_of(clock_min)
	for id: String in _act_index(act):
		var p: Dictionary = places[id]
		if not _in_window(h, p["hours"]):
			continue
		var d: float = (p["door"] as Vector2).distance_to(from) + (300.0 if str(p["tier"]) != tier else 0.0)
		if d < bd:
			bd = d
			best = id
	return best


var _acts_ix := {}


func _act_index(act: String) -> Array:
	if not _acts_ix.has(act):
		var out: Array = []
		for id: String in place_ids:
			var p: Dictionary = places[id]
			if (p["acts"] as Array).has(act) and str(p["kind"]) != "house":
				out.append(id)
		_acts_ix[act] = out
	return _acts_ix[act]


func _nearest_food_shop(c: Dictionary) -> String:
	var best := ""
	var bd := 1e18
	var h := _hour_of(clock_min)
	var from: Vector2 = c["spot"]
	var tier: String = str((places[c["home"]] as Dictionary)["tier"])
	for id: String in _act_index("BUY"):
		var p: Dictionary = places[id]
		if not _in_window(h, p["hours"]):
			continue
		var has := false
		for g: String in food:
			if (p["shop"] as Array).has(g) and float((p["stock"] as Dictionary).get(g, 0.0)) >= 1.0:
				has = true
				break
		if not has:
			continue
		var d: float = (p["door"] as Vector2).distance_to(from) + (300.0 if str(p["tier"]) != tier else 0.0)
		if d < bd:
			bd = d
			best = id
	return best


# ------------------------------------------------------------------------------------------------ the scheduler
var _due := {}                    # slice bucket -> [citizen idx]
var _due_cursor := 0


func _schedule(c: Dictionary) -> void:
	var b: int = maxi(int(ceil(float(c["task_end"]) / SLICE_MIN)), int(floor(clock_min / SLICE_MIN)) + 1)
	c["due"] = b
	if not _due.has(b):
		_due[b] = []
	(_due[b] as Array).append(int(c["idx"]))


## the walk to a place and the task there: out from where they stand to the streets, along those, and in to where they will stand.
## Somebody who is on the way goes on by it to the next node of the streets, or back to the last where none is ahead: nobody jumps, or
## leaves a way round something for the straight line through it. Who waits for a hoist steps out of the file again; who rides it rides on
func _assign(c: Dictionary, dest: String, act: String, dur: float, speed: float = WALK_M_MIN) -> void:
	if not places.has(dest):
		dest = str(c["home"])
	var p: Dictionary = places[dest]
	var stay: bool = str(c["place"]) == dest
	var end: Dictionary = c["end"]          # the way out from where they stand, or are going to
	if end.is_empty():
		end = _leg(places.get(str(c["place"]), places[c["home"]]), c["spot"], -1)
	var rows: Array = []                    # the walk, a row a point: [where, height, tier, how it is come to, its node or -1 (below that: a
	                                        # ride begins there, _setup_hoists), is it indoors]
	var t_next := NAN                       # when they are at the next corner of the walk in hand
	var na := -1                            # the node they go by
	var ts: PackedFloat32Array = c["ts"]
	if clock_min < float(c["t1"]) and ts.size() >= 2:
		var on: PackedInt32Array = c["on"]
		var k: int = clampi(ts.bsearch(clock_min, false), 1, ts.size() - 1)
		var cp := citizen_pos(c)
		rows.append([cp["pos"], float(cp.get("y", NAN)), str((c["ptiers"] as Array)[k - 1]), "walk", mini(on[k - 1], -1), not bool(cp["outdoor"])])
		var ahead := k
		while ahead < on.size() and on[ahead] == -1:
			ahead += 1
		var behind := k - 1
		while behind >= 0 and on[behind] < 0:
			behind -= 1
		var by: Array = range(k, mini(ahead, on.size() - 1) + 1)
		if behind >= 0 and (on[ahead] < -1 if ahead < on.size() else not stay):
			by = range(k - 1, behind - 1, -1)
		else:
			t_next = ts[k]
		for i: int in by:
			rows.append([(c["path"] as Array)[i], float((c["ys"] as Array)[i]), str((c["ptiers"] as Array)[i]), "walk", on[i], (c["in"] as PackedByteArray)[i] == 1])
		na = int(rows[-1][4])
	var prev: Dictionary = places.get(str(c["place"]), {})
	if not prev.is_empty() and c.has("slot"):
		(prev["taken"] as Dictionary).erase(int(c["slot"]))
	c.erase("slot")
	var target: Vector2
	var u_sp := Time.get_ticks_usec()
	if act == "SLEEP" or act == "REST" or act == "DEAD":
		target = c["bed"] if dest == str(c["home"]) else p["door"]
	elif (p["spots"] as Array).size() > 0:
		var taken: Dictionary = p["taken"]
		var si := 0
		while true:
			if not taken.has(si):
				target = _spot(p, si)
				if target.is_finite() and (not bool(p["outdoor"]) or not _stand_clash(target, str(c["id"])) or si > 400) or si > 4000:
					break
			si += 1
		if not target.is_finite():
			target = _spot(p, 0)
		taken[si] = c["id"]
		c["slot"] = si
	else:
		target = p["door"]
	u_sp = _prof("a_spot", u_sp)
	var goal := _leg(p, target, int(c.get("slot", -1)))
	if na < 0:
		var from: Vector2 = c["spot"]
		var within: bool = end["in"] and goal["in"]
		if stay and (within or from.distance_to(target) < 0.01 or footing == null or footing.clear(end["out"], goal["out"], float(p["y"]), float(p["y"]))):
			if rows.is_empty():
				rows.append([from, float(end["y"]), end["tier"], "walk", -1, end["in"]])
			for e: Dictionary in ([] if within else [end, goal]):
				if e["in"]:
					rows.append([e["out"], float(p["y"]), str(p["tier"]), "walk", -1, false])
			rows.append([target, float(p["y"]), str(p["tier"]), "walk", -1, goal["in"]])
		else:
			rows.append_array(_leg_rows(end).slice(0 if rows.is_empty() else 1))
			na = end["node"]
	if na >= 0:
		var nb: int = goal["node"]
		var tree := _tree_to(nb)
		if tree[na] < 0:
			metrics["route_failures"] += 1
		else:
			var mid: Array = _route_mid(na, nb, tree)
			for i in range(1, (mid[0] as Array).size()):
				rows.append([mid[0][i], mid[1][i], mid[2][i], mid[3][i], mid[4][i], false])
		var home: Array = _leg_rows(goal)
		home.reverse()
		rows.append_array(home.slice(1 if tree[na] >= 0 else 0))
	u_sp = _prof("a_route", u_sp)
	# the times: walked at the citizen's pace (slower on the stair), a hoist boarded at its next cradle with a seat
	var P: Array = []
	var Y: Array = []
	var TI: Array = []
	var T: Array = []
	var N := PackedInt32Array()
	var I := PackedByteArray()
	var t := clock_min
	for i in range(rows.size()):
		var r: Array = rows[i]
		if i > 0:
			var a: Array = rows[i - 1]
			var kind: String = r[3]
			if kind.begins_with("hoist:"):
				var h: Dictionary = hoists[int(kind.get_slice(":", 1))]
				var up: bool = r[2] == "rim"
				var got := _hoist_board(h, a[0], t, up, speed)
				var wait: Vector2 = got[1]
				var off: Vector2 = got[2]
				for s: Array in [[wait, t + (a[0] as Vector2).distance_to(wait) / speed, a[2], -1], [wait, got[0], a[2], h["ride"]], [off, got[0] + HOIST_RIDE, r[2], -1]]:
					P.append(s[0])
					T.append(s[1])
					Y.append(_bed_y(h, (s[0] as Vector2).y))
					TI.append(s[2])
					N.append(s[3])
					I.append(0)
				t = got[0] + HOIST_RIDE + off.distance_to(r[0]) / speed
			elif i == 1 and not is_nan(t_next):
				t = t_next
			else:
				t += (a[0] as Vector2).distance_to(r[0]) / (speed * (STAIR_SLOW if kind == "stair" else 1.0))
		P.append(r[0])
		T.append(t)
		Y.append(r[1])
		TI.append(r[2])
		N.append(r[4])
		I.append(int(r[5]))
	c["path"] = P
	c["ts"] = PackedFloat32Array(T)
	c["ys"] = Y
	c["ptiers"] = TI
	c["on"] = N
	c["in"] = I
	c["end"] = goal
	c["speed"] = speed
	c["t0"] = float(T[0])
	c["t1"] = float(T[-1])
	c["task_end"] = float(c["t1"]) + maxf(dur, 1.0)
	c["act"] = act
	c["place"] = dest
	_stand_release(c)
	c["spot"] = target
	c["face"] = facing.at(p, target, int(c["seed"]), act)
	c["pos"] = target
	if c.has("slot"):
		var key := Vector2i(int(floor(target.x / 0.7)), int(floor(target.y / 0.7)))
		if not _stand.has(key):
			_stand[key] = {}
		(_stand[key] as Dictionary)[c["id"]] = target
		c["stand_key"] = key
	_schedule(c)


var legs: BpLegs = null           # the ways looked up between the doors and standing places and the streets


## what is laid up for a place (bp_legs.gd): the way out from its doorstep, the way a cart comes to it, and those from its standing places,
## which are moved to where those begin
func _take_ways(p: Dictionary) -> void:
	var ok: Array = TIER_OK.get(str(p["tier"]), [p["tier"]])
	if legs.doors.has(p["id"]):
		p["way"] = legs.doors[p["id"]]
		p["way_to"] = _node_on(p["way"][-1], ok)
	if legs.carts.has(p["id"]):
		var line: Array = legs.carts[p["id"]][0]
		_cart_ends[p["door"]] = [_node_on(line[0], ok), line.slice(1), line.size() > 1, legs.carts[p["id"]][1]]
	if legs.spots.has(p["id"]):
		p["ways"] = legs.spots[p["id"]]
		p["ways_to"] = (p["ways"] as Array).map(func(w: PackedVector2Array) -> int: return _node_on(w[-1], ok))
		p["spots"] = (p["ways"] as Array).map(func(w: PackedVector2Array) -> Vector2: return w[0])
		for q: Vector2 in p["spots"]:
			_good[q] = q


## the way from a point somebody has in a place (`slot`: which of its standing places it is; -1: its door, or a bed) out to the streets:
## {pts: from there by the corners to a node, node, y and tier: the place's, in: are they indoors there, out: where they are first seen
## (the doorstep)}. A bed is indoors on a farm or a quay too, whose standing places are not
func _leg(p: Dictionary, at: Vector2, slot: int) -> Dictionary:
	var line := PackedVector2Array([at])
	var node := -1
	var within: bool = not bool(p["outdoor"]) or (slot < 0 and p.has("way"))
	if slot >= 0 and p.has("ways"):
		var i: int = slot % (p["ways"] as Array).size()
		node = p["ways_to"][i]
		line.append_array((p["ways"][i] as PackedVector2Array).slice(1 if p["ways"][i][0] == at else 0))
	elif p.has("way"):
		node = p["way_to"]
		line.append_array((p["way"] as PackedVector2Array).slice(1 if p["way"][0] == at else 0))
	else:
		node = _node_by(at, str(p["tier"]), float(p["y"]))
		line.append(nav_pts[node])
	return {"pts": line, "node": node, "y": float(p["y"]), "tier": str(p["tier"]), "in": within, "out": p["way"][0] if within and p.has("way") else at}


func _leg_rows(leg: Dictionary) -> Array:
	var out: Array = []
	for q: Vector2 in leg["pts"]:
		out.append([q, leg["y"], leg["tier"], "walk", -1, leg["in"] and out.is_empty()])
	var node: int = leg["node"]
	out[-1] = [nav_pts[node], nav_y[node], str(nav_tier[node]), "walk", node, false]
	return out


var _by := {}


## the node somebody at a point goes by who has no way laid up: the nearest they can walk straight to, or the nearest
func _node_by(at: Vector2, tier: String, y: float) -> int:
	var key := [at, tier]
	if not _by.has(key):
		_by[key] = nearest_nav(at, tier)
		if footing != null:
			var ok: Array = TIER_OK.get(tier, [tier])
			var near: Array = []
			for i in nav_pts.size():
				var d := nav_pts[i].distance_to(at)
				if d < 40.0 and ok.has(str(nav_tier[i])):
					near.append([d, i])
			near.sort()
			for u: Array in near.slice(0, 12):
				if footing.clear(at, nav_pts[u[1]], y, nav_y[u[1]]):
					_by[key] = u[1]
					break
	return _by[key]


var _stand := {}


## the si-th standing place in a place: its own spots, then rings of others round them. Out of doors, where the town is drawn, only
## where one can stand: a spot is laid out by the size of its lot, and one that falls in a basin, on a wall or in the house next
## door is moved to the nearest good place (_take_ways); a place on a ring that is no good, or not to be walked to from its spot, is INF
func _spot(p: Dictionary, si: int) -> Vector2:
	var sp: Array = p["spots"]
	var ring: int = si / sp.size()
	var ang: float = float(si) * 2.39996
	var at: Vector2 = sp[si % sp.size()]
	var off: Vector2 = Vector2(cos(ang), sin(ang)) * 1.1 * float(ring) if ring > 0 else Vector2.ZERO
	if footing == null or not bool(p["outdoor"]):
		return at + off
	var y := float(p["y"])
	if not _good.has(at):
		_good[at] = footing.stand(at, y)
	at = _good[at]
	if ring > 0 and not _good.has(at + off):
		_good[at + off] = at + off if footing.stands(at + off, y) and footing.clear(at, at + off, y, y) else Vector2.INF
	return _good[at + off] if ring > 0 else at


var _good := {}                   # a standing place as laid out -> where it is (_spot)


func _stand_clash(q: Vector2, cid: String) -> bool:
	var key := Vector2i(int(floor(q.x / 0.7)), int(floor(q.y / 0.7)))
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var cell: Dictionary = _stand.get(key + Vector2i(dx, dz), {})
			for o: String in cell.keys():
				if o != cid and (cell[o] as Vector2).distance_to(q) < 0.7:
					return true
	return false


func _stand_release(c: Dictionary) -> void:
	if c.has("stand_key"):
		var cell: Dictionary = _stand.get(c["stand_key"], {})
		cell.erase(c["id"])
		c.erase("stand_key")


func stacked_pairs(r: float = 0.6) -> int:
	var grid := {}
	var n := 0
	for c_v: Variant in citizens:
		var cp := citizen_pos(c_v as Dictionary)
		if not bool(cp["outdoor"]) or bool(cp["moving"]):
			continue
		var q: Vector2 = cp["pos"]
		var key := Vector2i(int(floor(q.x / r)), int(floor(q.y / r)))
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				for o: Variant in grid.get(key + Vector2i(dx, dz), []):
					if (o as Vector2).distance_to(q) < r:
						n += 1
		if not grid.has(key):
			grid[key] = []
		(grid[key] as Array).append(q)
	return n


func _complete(c: Dictionary) -> void:
	_needs_now(c)
	var act: String = str(c["act"])
	var n: Dictionary = c["needs"]
	var hh := _hh(c)
	var pantry: Dictionary = hh["pantry"]
	match act:
		"EAT":
			for g: String in food:
				if float(pantry.get(g, 0.0)) >= MEAL:
					pantry[g] = float(pantry[g]) - MEAL
					_book("consumed", g, MEAL)
					n["eat"] = 1.0
					metrics["meals"] += 1
					break
		"DRINK":
			n["drink"] = 1.0
			metrics["drinks"] += 1
		"BUY":
			_buy(c, hh)
		"DOLE":
			_dole(hh)
		"WORK":
			metrics["work_hours"] += (float(c["task_end"]) - float(c["t1"])) / 60.0
		"LOAD":
			_porter_pick(c)
		"UNLOAD":
			_porter_drop(c)
		"SLEEP", "REST", "RELAX":
			n["sleep"] = minf(1.0, float(n["sleep"]) + 0.6)
			n["rest"] = 1.0
		"SOCIALIZE", "PLAY":
			n["social"] = 1.0
	if act in ["SOCIALIZE", "EAT"] and str((places[str(c["place"])] as Dictionary)["kind"]) == "tavern":
		n["drink"] = 1.0
	_choose_task(c)


func _buy(c: Dictionary, hh: Dictionary) -> void:
	var p: Dictionary = places[c["place"]]
	var stock: Dictionary = p["stock"]
	for g: String in food:
		if not (p["shop"] as Array).has(g):
			continue
		var need: float = float((hh["members"] as Array).size()) * MEAL * 6.0
		var pr: float = float(PRICE.get(g, 1.0)) * price_factor(g)
		var q: float = minf(need, float(stock.get(g, 0.0)))
		if float(hh["purse"]) < q * pr:
			q = float(hh["purse"]) / maxf(pr, 0.01)
		var cost: float = q * pr
		if q >= MEAL:
			stock[g] = float(stock[g]) - q
			(hh["pantry"] as Dictionary)[g] = float((hh["pantry"] as Dictionary).get(g, 0.0)) + q
			hh["purse"] = float(hh["purse"]) - cost
			p["cash"] = float(p["cash"]) + cost
			metrics["purchases"] += 1
			return
	_dole(hh)


## the Council's dole from the granary: a move between two stocks, so a hungry house is never left walking shop to shop
func _dole(hh: Dictionary) -> void:
	for g2: String in food:
		var store := _store_for(g2)
		if not store.is_empty() and float((store["stock"] as Dictionary).get(g2, 0.0)) >= 2.0:
			(store["stock"] as Dictionary)[g2] = float((store["stock"] as Dictionary)[g2]) - 2.0
			(hh["pantry"] as Dictionary)[g2] = float((hh["pantry"] as Dictionary).get(g2, 0.0)) + 2.0
			metrics["doles"] = int(metrics.get("doles", 0)) + 1
			return
	metrics["hungry"] = int(metrics.get("hungry", 0)) + 1


# ================================================================================================================ items
func item_of(g: String) -> String:
	return "bp_" + g


func _register_goods_as_items() -> void:
	var specs := {}
	for g: String in goods:
		specs[item_of(g)] = {"label": g.replace("_", " ").capitalize(), "unit_kg": 1.0, "food": food.has(g), "stack": 50}
	KItems.register_goods(specs)


var _invs := {}


## a citizen's KInventory (made the first time it carries anything: a porter's loads, a carter's, what it bought)
func get_citizen_inventory(ci: int) -> RefCounted:
	if ci < 0 or ci >= citizens.size():
		return null
	if not _invs.has(ci):
		_invs[ci] = KInventory.new(PORTER_STRENGTH + 4.0 * _h(ci, 31))
	return _invs[ci]


# ================================================================================================================ economy
func _book(col: String, g: String, q: float) -> void:
	if not ledger.has(g):
		ledger[g] = {"opening": 0.0, "made": 0.0, "imported": 0.0, "exported": 0.0, "consumed": 0.0, "spoiled": 0.0, "stolen": 0.0}
	(ledger[g] as Dictionary)[col] = float((ledger[g] as Dictionary)[col]) + q


func _add_into(out: Dictionary, d: Dictionary) -> void:
	for g: String in d:
		out[g] = float(out.get(g, 0.0)) + float(d[g])


func _holdings() -> Dictionary:
	var out := {}
	for g: String in goods:
		out[g] = 0.0
	for id: String in place_ids:
		_add_into(out, (places[id] as Dictionary)["stock"])
	for hh_v: Variant in households:
		_add_into(out, (hh_v as Dictionary)["pantry"])
	for sh_v: Variant in ships:
		if str((sh_v as Dictionary)["state"]) == "here":
			_add_into(out, (sh_v as Dictionary)["cargo"])
	for c_v: Variant in citizens:
		if not ((c_v as Dictionary)["load"] as Dictionary).is_empty():
			_add_into(out, (c_v as Dictionary)["load"])
	for h_v: Variant in hoists:
		for f_v: Variant in ((h_v as Dictionary)["flight"] as Array):
			_add_into(out, (f_v as Dictionary)["up"])
			_add_into(out, (f_v as Dictionary)["down"])
	for ct_v: Variant in carts:
		_add_into(out, (ct_v as Dictionary)["load"])
	_add_into(out, player_bag)
	return out


func _money_total() -> float:
	var m: float = float(money["treasury"])
	for id: String in place_ids:
		m += float((places[id] as Dictionary)["cash"])
	for hh_v: Variant in households:
		m += float((hh_v as Dictionary)["purse"])
	for sh_v: Variant in ships:
		if str((sh_v as Dictionary)["state"]) == "here":
			m += float((sh_v as Dictionary)["purse"])
	return m


func _seed_stocks() -> void:
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var st: Dictionary = p["stock"]
		for g: String in (p["shop"] as Array):
			st[g] = 40.0
		var rc: Dictionary = p["recipe"]
		if not rc.is_empty():
			for g: String in (rc.get("in", {}) as Dictionary):
				st[g] = float(st.get(g, 0.0)) + 30.0
		if p.has("open_stock"):
			_add_into(st, p["open_stock"])
		elif bool(p["store"]):
			for g: String in ["sweet_potato", "taro", "fish", "rice", "coke_coal", "sail_hemp"]:
				st[g] = float(st.get(g, 0.0)) + 60.0
		p["cash"] = 60.0
	money["treasury"] = 20000.0


func reset_ledger() -> void:
	ledger = {}
	var h := _holdings()
	for g: String in h.keys():
		_book("opening", g, float(h[g]))
	money["opening"] = _money_total()
	money["imported"] = 0.0
	money["exported"] = 0.0
	money["stolen"] = 0.0


func get_ledger_report() -> Dictionary:
	var h := _holdings()
	var worst := 0.0
	var rows := {}
	for g: String in ledger.keys():
		var L: Dictionary = ledger[g]
		var expect: float = float(L["opening"]) + float(L["made"]) + float(L["imported"]) - float(L["exported"]) - float(L["consumed"]) - float(L["spoiled"]) - float(L["stolen"])
		var res: float = float(h.get(g, 0.0)) - expect
		rows[g] = {"closing": h.get(g, 0.0), "made": L["made"], "consumed": L["consumed"], "imported": L["imported"], "exported": L["exported"], "stolen": L["stolen"], "residual": res}
		worst = maxf(worst, absf(res))
	var mres: float = _money_total() - (float(money["opening"]) + float(money["imported"]) - float(money["exported"]) - float(money["stolen"]))
	return {"max_abs_residual": worst, "money_residual": mres, "ok": worst < 0.01 and absf(mres) < 0.01, "goods": rows}


func ledger_report() -> Dictionary:
	return get_ledger_report()


## the hour's work: the recipes for the hands present, the made goods to the stores (the cove's to the quay, for the hoists),
## the shops restocked from the stores
func _produce_hour() -> void:
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var rc: Dictionary = p["recipe"]
		if rc.is_empty() or bool(p.get("burnt", false)):
			continue
		var present := 0
		for cid: Variant in (p["workers"] as Array):
			var c: Dictionary = _cit(str(cid))
			if not c.is_empty() and str(c["act"]) == "WORK" and str(c["place"]) == id and clock_min >= float(c["t1"]):
				present += 1
		if present == 0:
			continue
		var batches: float = float(rc["per_hour"]) * minf(1.0, float(present) / maxf(1.0, float(p["posts"])))
		var st: Dictionary = p["stock"]
		for g: String in (rc.get("in", {}) as Dictionary):
			var need: float = float((rc["in"] as Dictionary)[g]) * batches
			if need > 0.0 and float(st.get(g, 0.0)) < need:
				batches = batches * float(st.get(g, 0.0)) / need
		if batches <= 0.0:
			continue
		for g: String in (rc.get("in", {}) as Dictionary):
			var q: float = float((rc["in"] as Dictionary)[g]) * batches
			st[g] = float(st[g]) - q
			_book("consumed", g, q)
		var outs: Array = rc["out"]
		for g: String in outs:
			var q2: float = batches / float(outs.size())
			st[g] = float(st.get(g, 0.0)) + q2
			_book("made", g, q2)
			metrics["produced"] += q2
	# the made goods carried to the stores (a move between two stocks): the rim's to its stores, the cove's onto the quay
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if (p["recipe"] as Dictionary).is_empty() or bool(p["store"]):
			continue
		for g: String in ((p["recipe"] as Dictionary)["out"] as Array):
			var q3: float = float((p["stock"] as Dictionary).get(g, 0.0))
			if q3 < 8.0:
				continue
			var dst: Dictionary = places[_quay_id] if str(p["tier"]) == "cove" and _quay_id != "" else _store_for(g, "rim")
			if dst.is_empty():
				continue
			(p["stock"] as Dictionary)[g] = 0.0
			(dst["stock"] as Dictionary)[g] = float((dst["stock"] as Dictionary).get(g, 0.0)) + q3
	# restock: the shops and works draw what they sell and burn from the stores (paid to the treasury)
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if bool(p["store"]):
			continue
		var wants: Array = (p["shop"] as Array).duplicate()
		for g: String in ((p["recipe"] as Dictionary).get("in", {}) as Dictionary):
			if not wants.has(g):
				wants.append(g)
		for g: String in wants:
			if float((p["stock"] as Dictionary).get(g, 0.0)) >= 30.0:
				continue
			var src := _store_for(g, str(p["tier"]))
			if src.is_empty() or src == p:
				continue
			var pr: float = float(PRICE.get(g, 1.0)) * 0.8
			var q: float = minf(60.0 - float((p["stock"] as Dictionary).get(g, 0.0)), float((src["stock"] as Dictionary).get(g, 0.0)) - float(_reserved_at(str(src["id"])).get(g, 0.0)))
			if q <= 0.0:
				continue
			if float(p["cash"]) < q * pr:
				q = float(p["cash"]) / maxf(pr, 0.01)
			if q <= 0.0:
				continue
			(src["stock"] as Dictionary)[g] = float((src["stock"] as Dictionary)[g]) - q
			(p["stock"] as Dictionary)[g] = float((p["stock"] as Dictionary).get(g, 0.0)) + q
			p["cash"] = float(p["cash"]) - q * pr
			money["treasury"] = float(money["treasury"]) + q * pr


## the store holding most of a good (on a tier first)
func _store_for(g: String, tier: String = "") -> Dictionary:
	var best: Dictionary = {}
	var bq := -1.0
	for pass_i in range(2):
		for id: String in place_ids:
			var p: Dictionary = places[id]
			if not bool(p["store"]) or (pass_i == 0 and tier != "" and str(p["tier"]) != tier):
				continue
			var q: float = float((p["stock"] as Dictionary).get(g, 0.0))
			if q > bq:
				bq = q
				best = p
		if bq > 0.0:
			return best
	return best


func _end_of_day() -> void:
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if float(p["cash"]) > 40.0:
			money["treasury"] = float(money["treasury"]) + float(p["cash"]) - 40.0
			p["cash"] = 40.0
	var workers: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["work"]) != "" and str(c["age"]) == "adult" and not bool(c.get("dead", false)):
			workers.append(c)
	if workers.is_empty():
		return
	var pay: float = minf(2.5, maxf(0.0, float(money["treasury"]) - 2000.0) / float(workers.size()))
	metrics["wage"] = pay
	metrics["wages_unpaid_share"] = clampf(1.0 - pay / 2.5, 0.0, 1.0)
	for c_v: Variant in workers:
		var hh := _hh(c_v as Dictionary)
		money["treasury"] = float(money["treasury"]) - pay
		hh["purse"] = float(hh["purse"]) + pay


# ------------------------------------------------------------------------------------------------ prices (Skywatch's rule)
const PRICE_MEMORY_H := 48.0
const PRICE_MIN := 0.6
const PRICE_MAX := 2.2
const PRICE_SHORT := 1.35
const PRICE_GLUT := 0.75
var _price_ref := {}
var _price_fac := {}


func _tick_prices(hrs: float) -> void:
	var hold: Dictionary = _holdings()
	var k: float = clampf(hrs / PRICE_MEMORY_H, 0.0, 1.0)
	for g: String in goods:
		var h: float = float(hold.get(g, 0.0))
		if not _price_ref.has(g):
			_price_ref[g] = h
			_price_fac[g] = 1.0
			continue
		var ref: float = float(_price_ref[g]) + (h - float(_price_ref[g])) * k
		_price_ref[g] = ref
		_price_fac[g] = clampf(sqrt(ref / maxf(h, maxf(0.08 * ref, 0.5))), PRICE_MIN, PRICE_MAX) if ref >= 2.0 else 1.0


func price_factor(good: String) -> float:
	return float(_price_fac.get(good, 1.0))


# ================================================================================================================ ships
## the four SIM.trade lines (bp-sim.json trades): each line's carriers come in on a period of its `minutes` at sea and
## `mins` at the berth, staggered; each berths at its line's berths (the contraband luggers in the cave vault), is unloaded
## by the riggers, sells its cargo to the Council, takes on its outbound and sails
const LINE_BERTHS := {"bpBlockadeLugger": ["berth:lugger_cave_1", "berth:lugger_cave_2", "berth:lugger_kettle_1", "berth:lugger_kettle_2"],
	"yonniTradeGalley": ["berth:yonni_galley_1", "berth:lugger_kettle_1"], "hkWhaler": ["berth:hk_whaler_1", "berth:ark_tri_1"],
	"bpDeltaSkiff": ["berth:skiff_delta_1", "berth:skiff_delta_2"]}
var berths := {}
var down_orders := {}             # good -> units wanted down the hoists for the ships' outbound
var _ship_made := {}
const THROAT := Vector2(0.0, 392.0)


func _berth(id: String) -> Dictionary:
	if berths.is_empty():
		for b_v: Variant in (laid.get("berths", []) as Array):
			var b: Dictionary = b_v
			berths[str(b["id"])] = b
	return berths.get(id, {})


## the water route from a line's hub through the jaws' throat to a berth (the vault's through its mouth)
func _ship_route(hub: Vector2, b: Dictionary) -> Array:
	var bp := Vector2(float(b["x"]), float(b["z"]))
	var r: Array = [hub, THROAT + Vector2(0, 80), THROAT, THROAT + Vector2(0, -90)]
	match str(b.get("where", "kettle")):
		"vault":
			var mouth: Dictionary = ((laid.get("extras", {}) as Dictionary).get("vault", {}) as Dictionary).get("mouth", {"x": -212, "z": -5})
			var mv := Vector2(float(mouth["x"]), float(mouth["z"]))
			r.append(mv + Vector2(70, 0))
			r.append(mv)
		"hoist":
			r.append(Vector2(bp.x, -60.0))
			r.append(Vector2(bp.x, -98.0))
		_:
			r.append(Vector2(bp.x, bp.y + 50.0))
	r.append(bp)
	return r


func _hub_of(line: Dictionary) -> Vector2:
	var hid := "hub_" + str(line.get("partner", ""))
	for n_v: Variant in ((tune.get("nav", {}) as Dictionary).get("nodes", []) as Array):
		if str((n_v as Dictionary)["id"]) == hid:
			return Vector2(float((n_v as Dictionary)["x"]), float((n_v as Dictionary)["z"])) + Vector2(0, 260)
	return Vector2(0, 800)


func _spawn_due_ships(initial: bool) -> void:
	for lid: String in lines:
		var line: Dictionary = lines[lid]
		var per: float = float(line.get("minutes", 360)) + float(line.get("mins", 60))
		var nc: int = maxi(1, int(line.get("carriers", 1)))
		for k in range(nc):
			var off: float = 360.0 + float(line.get("stagger", 0)) + float(k) * per / float(nc)
			var n: int = int(floor((clock_min - off) / per))
			for nn in range(n, n + 2):
				var t_arr: float = off + float(nn) * per
				var id := "%s.%d.%d" % [lid, k, nn]
				if _ship_made.has(id) or t_arr > clock_min + 600.0:
					continue
				var hub := _hub_of(line)
				var vessel: String = str(line.get("vessel", "bpBlockadeLugger"))
				var bid := _free_berth(vessel, t_arr, bool(line.get("contraband", false)))
				var b := _berth(bid)
				if b.is_empty():
					continue
				var route := _ship_route(hub, b)
				var L := 0.0
				for i in range(route.size() - 1):
					L += (route[i] as Vector2).distance_to(route[i + 1])
				var t_start: float = t_arr - L / SHIP_M_MIN
				if t_start < clock_min - 1.0 and (initial or t_arr <= clock_min):
					_ship_made[id] = true
					continue           # (one already in when the clock started: not booked half-way)
				_ship_made[id] = true
				var cargo := {}
				for g: String in (line.get("inn", []) as Array):
					cargo[g] = float(((line.get("expect", {}) as Dictionary).get("battered_port", {}) as Dictionary).get(g, 30.0)) * (0.8 + 0.4 * _h(nn, k, 51))
				var sh := {"id": id, "line": lid, "name": "%s (%s)" % [str(b.get("vessel", {}).get("name", vessel)), str(line.get("partnerName", ""))], "vessel": vessel,
					"rs_key": str((b.get("vessel", {}) as Dictionary).get("rsKey", "vothDhow")), "berth": bid, "where": str(b.get("where", "kettle")),
					"from": lid, "state": "coming", "route": route, "route_len": L, "t_start": t_start, "t_arrive": t_arr, "t_leave": t_arr + float(line.get("mins", 60)),
					"cargo": cargo, "purse": 400.0 + 400.0 * _h(nn, k, 52), "to_load": {}, "loaded": 0.0, "camels": 1, "drovers": 0,
					"store": _vault_id if str(b.get("where", "")) == "vault" and _vault_id != "" else _quay_id}
				ships.append(sh)
				_berth_place(sh)


func _free_berth(vessel: String, t_arr: float, contraband: bool) -> String:
	var cands: Array = LINE_BERTHS.get(vessel, ["berth:lugger_kettle_1"])
	if vessel == "bpBlockadeLugger" and not contraband:
		cands = ["berth:lugger_kettle_1", "berth:lugger_kettle_2"]
	for bid: String in cands:
		var busy := false
		for sh_v: Variant in ships:
			var sh: Dictionary = sh_v
			if str(sh["berth"]) == bid and str(sh["state"]) != "gone" and t_arr < float(sh["t_leave"]) + MAX_DWELL + 30.0 and t_arr > float(sh["t_start"]) - 30.0:
				busy = true
		if not busy:
			return bid
	return ""


## the porters' place by a ship: the quay's edge at its berth (an anchored hull's boats bring its cargo to the quay steps)
func _berth_place(sh: Dictionary) -> void:
	var pid := "bp.berth.%s" % str(sh["berth"]).get_slice(":", 1)
	if places.has(pid):
		sh["pplace"] = pid
		return
	var b := _berth(str(sh["berth"]))
	var bp := Vector2(float(b["x"]), float(b["z"]))
	var at: Vector2
	var tier := "cove"
	var y := NAN
	if str(b.get("where", "")) == "vault":
		at = nav_pts[nearest_nav(bp, "cove")]
		y = 3.2
		if footing != null:
			# (the cave's water has no floor: the nearest to the ship, on the wharf or the gallery)
			y = float(town.call("floor_at", bp.x, bp.y))
			at = footing.stand(bp, y, 30.0)
			y = footing.floor_at(at, y)
	else:
		at = Vector2(clampf(bp.x, -250.0, 250.0), -104.0)
	var p := _add_place(pid, {"kind": "berth", "acts": ["WORK"], "hours": [0, 24], "outdoor": true, "tier": tier, "y": y, "name": "the berth"})
	p["door"] = at
	p["centre"] = at
	p["look"] = bp
	for s in range(8):
		(p["spots"] as Array).append(at + Vector2(-5.0 + 1.5 * s, -1.0 - 1.2 * float(s % 2)))
	_take_ways(p)
	sh["pplace"] = pid


func _ship_pos(sh: Dictionary, t: float) -> Dictionary:
	var route: Array = sh["route"]
	var L: float = float(sh["route_len"])
	var s: float
	var back := false
	if t < float(sh["t_arrive"]):
		s = (t - float(sh["t_start"])) * SHIP_M_MIN
	elif t < float(sh["t_leave"]) or str(sh["state"]) == "here":
		s = L
	else:
		s = L - (t - float(sh["t_leave"])) * SHIP_M_MIN
		back = true
	if s < 0.0 or s > L + 1e-3:
		return {"on": false}
	var acc := 0.0
	for i in range(route.size() - 1):
		var a: Vector2 = route[i]
		var b: Vector2 = route[i + 1]
		var sl: float = a.distance_to(b)
		if acc + sl >= s - 1e-6:
			var p: Vector2 = a.lerp(b, clampf((s - acc) / maxf(sl, 1e-6), 0.0, 1.0))
			var d: Vector2 = (b - a).normalized() * (-1.0 if back else 1.0)
			if s >= L - 1e-3:
				var bb := _berth(str(sh["berth"]))
				return {"pos": p, "yaw": float(bb.get("ry", 0.0)), "moving": false, "on": true}
			return {"pos": p, "yaw": atan2(d.x, d.y), "moving": true, "on": true}
		acc += sl
	return {"on": false}


## Esper's name (es_host draws a dot for each): where a ship is
func _caravan_pose(cv: Dictionary, _k: int, t: float) -> Dictionary:
	return _ship_pos(cv, t)


func _tick_ships() -> void:
	for sh_v: Variant in ships:
		var sh: Dictionary = sh_v
		var line: Dictionary = lines.get(str(sh["line"]), {})
		if str(sh["state"]) == "coming" and clock_min >= float(sh["t_arrive"]):
			sh["state"] = "here"
			metrics["caravan_arrivals"] += 1
			metrics["arrivals:" + str(sh["line"])] = int(metrics.get("arrivals:" + str(sh["line"]), 0)) + 1
			for g: String in (sh["cargo"] as Dictionary):
				_book("imported", g, float((sh["cargo"] as Dictionary)[g]))
			money["imported"] = float(money["imported"]) + float(sh["purse"])
			_trade(sh)
			_news_ship_in(sh)
		elif str(sh["state"]) == "here":
			var done: bool = (sh["cargo"] as Dictionary).is_empty() or _cargo_total(sh["cargo"]) < 0.5
			var loaded: bool = _cargo_total(sh["to_load"]) < 0.5
			if clock_min >= float(sh["t_arrive"]) + float(line.get("mins", 60)) and ((done and loaded) or clock_min >= float(sh["t_arrive"]) + MAX_DWELL):
				_ship_leave(sh)
	var keep: Array = []
	for sh_v: Variant in ships:
		var sh: Dictionary = sh_v
		if str(sh["state"]) == "gone" and clock_min > float(sh["t_leave"]) + float(sh["route_len"]) / SHIP_M_MIN + 5.0:
			continue
		keep.append(sh)
	ships.clear()
	ships.append_array(keep)


func _cargo_total(d: Dictionary) -> float:
	var s := 0.0
	for g: String in d:
		s += float(d[g])
	return s


func _ship_leave(sh: Dictionary) -> void:
	sh["state"] = "gone"
	sh["t_leave"] = clock_min
	metrics["caravan_departures"] += 1
	metrics["departures:" + str(sh["line"])] = int(metrics.get("departures:" + str(sh["line"]), 0)) + 1
	for g: String in (sh["cargo"] as Dictionary):
		_book("exported", g, float((sh["cargo"] as Dictionary)[g]))
	money["exported"] = float(money["exported"]) + float(sh["purse"])
	_news_ship_out(sh)
	# what it did not take is no longer wanted down the hoists
	for g: String in (sh["to_load"] as Dictionary):
		if down_orders.has(g):
			down_orders[g] = maxf(0.0, float(down_orders[g]) - float((sh["to_load"] as Dictionary)[g]))
	sh["to_load"] = {}
	sh["cargo"] = {}
	sh["purse"] = 0.0


## at the berth: the ship sells its cargo to the Council's factors (the treasury pays, at the town's price and what the
## news has made of it) and orders its outbound from the town's stores (the porters load it; what is up on the rim comes
## down the hoists)
func _trade(sh: Dictionary) -> void:
	var line: Dictionary = lines.get(str(sh["line"]), {})
	var outbound := {}
	for g: String in (sh["cargo"] as Dictionary):
		var q: float = float((sh["cargo"] as Dictionary)[g])
		var pay: float = q * float(PRICE.get(g, 1.0)) * 0.85 * price_factor(g) * float(_trade_bias(sh, g, "in")["price"])
		pay = minf(pay, maxf(0.0, float(money["treasury"])))
		money["treasury"] = float(money["treasury"]) - pay
		sh["purse"] = float(sh["purse"]) + pay
	sh["sold"] = (sh["cargo"] as Dictionary).duplicate()
	var store_id: String = str(sh["store"])
	for g: String in (line.get("out", []) as Array):
		var want: float = float(((line.get("expect", {}) as Dictionary).get(str(line.get("partner", "")), {}) as Dictionary).get(g, 30.0)) * float(_trade_bias(sh, g, "out")["qty"])
		var held := 0.0
		for id: String in place_ids:
			var p: Dictionary = places[id]
			if bool(p["store"]):
				held += float((p["stock"] as Dictionary).get(g, 0.0)) - float(_reserved_at(id).get(g, 0.0))
		var q2: float = minf(want, held * 0.5)
		var pr: float = float(PRICE.get(g, 1.0)) * 1.1 * price_factor(g)
		q2 = minf(q2, float(sh["purse"]) / maxf(pr, 0.01) * 0.8)
		if q2 < 1.0:
			continue
		outbound[g] = q2
		var here_q: float = float(((places[store_id] as Dictionary)["stock"] as Dictionary).get(g, 0.0)) - float(_reserved_at(store_id).get(g, 0.0))
		if here_q < q2:
			if store_id == _vault_id:
				# (the vault's luggers take what the vault holds and what the quay can send through the passage)
				_move_between(_quay_id, _vault_id, g, q2 - maxf(0.0, here_q))
			else:
				down_orders[g] = float(down_orders.get(g, 0.0)) + (q2 - maxf(0.0, here_q))
	sh["to_load"] = outbound
	metrics["caravan_trades"] += 1


func _move_between(a: String, b: String, g: String, q: float) -> float:
	if a == "" or b == "" or not places.has(a) or not places.has(b):
		return 0.0
	var sa: Dictionary = (places[a] as Dictionary)["stock"]
	var m: float = minf(q, float(sa.get(g, 0.0)))
	if m <= 0.0:
		return 0.0
	sa[g] = float(sa[g]) - m
	((places[b] as Dictionary)["stock"] as Dictionary)[g] = float(((places[b] as Dictionary)["stock"] as Dictionary).get(g, 0.0)) + m
	return m


## goods at a store promised to a ship in (what the hoists and the shops must leave)
func _reserved_at(store_id: String) -> Dictionary:
	var out := {}
	for sh_v: Variant in ships:
		var sh: Dictionary = sh_v
		if str(sh["state"]) == "here" and str(sh["store"]) == store_id:
			_add_into(out, sh["to_load"])
	return out


## a rigger's next job by a ship: carry its cargo ashore, or the outbound aboard ({} none)
func _porter_job(c: Dictionary) -> Dictionary:
	if not ((c["load"] as Dictionary).is_empty()):
		var sh0 := _ship_by_id(str(c.get("job_ship", "")))
		var to: String = str(c.get("job_to", _quay_id))
		if to == "ship" and not sh0.is_empty():
			return {"place": sh0["pplace"], "act": "UNLOAD", "dur": 1.5}
		return {"place": to if places.has(to) else _quay_id, "act": "UNLOAD", "dur": 1.5}
	var tier: String = str((places[str(c["work"])] as Dictionary)["tier"])
	if tier != "cove":
		return {}
	for sh_v: Variant in ships:
		var sh: Dictionary = sh_v
		if str(sh["state"]) != "here":
			continue
		var claimed: float = float(sh.get("claimed_in", 0.0))
		if _cargo_total(sh["cargo"]) - claimed > 0.5:
			sh["claimed_in"] = claimed + PORTER_LOAD
			c["job_ship"] = sh["id"]
			c["job_dir"] = "in"
			return {"place": sh["pplace"], "act": "LOAD", "dur": 1.5}
		var st: Dictionary = (places[str(sh["store"])] as Dictionary)["stock"]
		var claimed_out: float = float(sh.get("claimed_out", 0.0))
		var avail := 0.0
		for g: String in (sh["to_load"] as Dictionary):
			avail += minf(float((sh["to_load"] as Dictionary)[g]), float(st.get(g, 0.0)))
		if avail - claimed_out > 0.5:
			sh["claimed_out"] = claimed_out + PORTER_LOAD
			c["job_ship"] = sh["id"]
			c["job_dir"] = "out"
			return {"place": sh["store"], "act": "LOAD", "dur": 1.5}
	return {}


func _ship_by_id(id: String) -> Dictionary:
	for sh_v: Variant in ships:
		if str((sh_v as Dictionary)["id"]) == id:
			return sh_v
	return {}


## a porter takes up a load (into its KInventory): from the ship's hold, or the outbound from the store
func _porter_pick(c: Dictionary) -> void:
	var sh := _ship_by_id(str(c.get("job_ship", "")))
	if sh.is_empty() or str(sh["state"]) != "here":
		return
	var inv := get_citizen_inventory(int(c["idx"]))
	var room := PORTER_LOAD
	if str(c.get("job_dir", "in")) == "in":
		sh["claimed_in"] = maxf(0.0, float(sh.get("claimed_in", 0.0)) - PORTER_LOAD)
		for g: String in (sh["cargo"] as Dictionary).keys():
			var q: float = minf(float((sh["cargo"] as Dictionary)[g]), room)
			if q <= 0.0:
				continue
			(sh["cargo"] as Dictionary)[g] = float((sh["cargo"] as Dictionary)[g]) - q
			if float((sh["cargo"] as Dictionary)[g]) < 1e-6:
				(sh["cargo"] as Dictionary).erase(g)
			(c["load"] as Dictionary)[g] = float((c["load"] as Dictionary).get(g, 0.0)) + q
			inv.call("add_bulk", item_of(g), q)
			room -= q
			if room <= 0.0:
				break
		c["job_to"] = str(sh["store"])
	else:
		sh["claimed_out"] = maxf(0.0, float(sh.get("claimed_out", 0.0)) - PORTER_LOAD)
		var st: Dictionary = (places[str(sh["store"])] as Dictionary)["stock"]
		for g: String in (sh["to_load"] as Dictionary).keys():
			var q2: float = minf(minf(float((sh["to_load"] as Dictionary)[g]), float(st.get(g, 0.0))), room)
			if q2 <= 0.0:
				continue
			st[g] = float(st[g]) - q2
			(sh["to_load"] as Dictionary)[g] = float((sh["to_load"] as Dictionary)[g]) - q2
			(c["load"] as Dictionary)[g] = float((c["load"] as Dictionary).get(g, 0.0)) + q2
			inv.call("add_bulk", item_of(g), q2)
			room -= q2
			if room <= 0.0:
				break
		c["job_to"] = "ship"


## the load set down: in the store, or aboard (the ship pays for its outbound as it comes aboard)
func _porter_drop(c: Dictionary) -> void:
	var load: Dictionary = c["load"]
	if load.is_empty():
		return
	var inv := get_citizen_inventory(int(c["idx"]))
	var to: String = str(c.get("job_to", _quay_id))
	var sh := _ship_by_id(str(c.get("job_ship", "")))
	for g: String in load:
		var q: float = float(load[g])
		inv.call("remove_bulk", item_of(g), q)
		if to == "ship" and not sh.is_empty() and str(sh["state"]) == "here":
			(sh["cargo"] as Dictionary)[g] = float((sh["cargo"] as Dictionary).get(g, 0.0)) + q
			var pr: float = q * float(PRICE.get(g, 1.0)) * 1.1 * price_factor(g)
			var paid: float = minf(pr, float(sh["purse"]))
			sh["purse"] = float(sh["purse"]) - paid
			money["treasury"] = float(money["treasury"]) + paid
		else:
			var dst: String = to if places.has(to) and to != "ship" else (str(sh.get("store", _quay_id)) if not sh.is_empty() else _quay_id)
			((places[dst] as Dictionary)["stock"] as Dictionary)[g] = float(((places[dst] as Dictionary)["stock"] as Dictionary).get(g, 0.0)) + q
	c["load"] = {}
	c.erase("job_to")
	metrics["porter_trips"] += 1


# ================================================================================================================ carts
## six carters' hand carts on the rim (the tune's carts: bp_carter): from a hoist's head to the rim's stores (the granary
## for food) and back with what the ships want down. A trip is legs along the rim's ways at CART_M_MIN, planned whole (_cart_trip), with
## its start put back until it has every stop to itself and no cart going the same way comes within CART_HEADWAY of it (sequential
## headway): till then the cart stands in its bay. The carts keep to the right of the way's middle (CART_LANE)
var carts: Array = []


func _setup_carts() -> void:
	var yard: String = _rimwh_id
	if yard == "":
		return
	var carters: Array = []
	for cid: Variant in ((places[yard] as Dictionary)["workers"] as Array):
		carters.append(str(cid))
	var bays := _bays_near(places[yard]["door"], maxi(6, carters.size()))
	for k in range(carters.size()):
		var c := _cit(str(carters[k]))
		c["cart"] = k
		var bay: Array = bays[k % bays.size()]
		carts.append({"i": k, "carter": c["id"], "yard": yard, "bay": bay[0], "legs": [_parked(bay[0], bay[1])], "t_free": 0.0, "load": {}, "job": {}, "trips": 0})


const CART_VERGE := 1.0           # m from the edge of a street to the middle of a cart parked beside it


## where carts are parked near a door: beside the rim's streets, on the side away from it where nothing goes off, 6.5 m apart or more, each
## a node of the ways of its own: [where, the yaw of the street]
func _bays_near(door: Vector2, n: int) -> Array:
	var cand: Array = []
	for i in range(nav_pts.size()):
		if str(nav_tier[i]) == "rim" and nav_way[i] >= 0 and (nav_adj[i] as Array).size() == 2 and nav_pts[i].distance_to(door) < 60.0:
			cand.append([nav_pts[i].distance_to(door), i, int(nav_adj[i][0][0]), int(nav_adj[i][1][0])])
	cand.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var out: Array = []
	for c: Array in cand:
		var p: Vector2 = nav_pts[c[1]]
		var d := (nav_pts[c[3]] - nav_pts[c[2]]).normalized()
		var off := _right(d) if _right(d).dot(door - p) < 0.0 else -_right(d)
		var q := (p + off * (nav_w[c[1]] * 0.5 + CART_VERGE)).snappedf(0.01)
		if _line_clips(q - d * 2.5, q + d * 2.5) or out.any(func(b: Array) -> bool: return (b[0] as Vector2).distance_to(q) < 6.5):
			continue
		var at := _nav_add(q, "rim", nav_way[c[1]], nav_w[c[1]])
		for i: int in c.slice(1):
			_nav_link(at, i)
		out.append([q, atan2(d.x, d.y)])
		if out.size() >= n:
			break
	_trees = {}                                                    # (the ways have new nodes)
	if out.is_empty():
		out.append([door, 0.0])
	return out


## the leg of a cart that is parked
func _parked(bay: Vector2, yaw: float) -> Dictionary:
	return {"pts": [bay, bay], "t0": clock_min, "t1": clock_min, "to": bay, "off": 0.0, "end": bay, "end_yaw": yaw}


const CART_HAND := 2.05           # m from the middle of a cart's axle to its carter, who goes before it (the hand cart of bp_ships.gd)
const CART_LOAD_MIN := 2.0        # it stands so long to be loaded or unloaded
const CART_TURN_MIN := 1.0        # and is turned about so quickly, before it goes on
const CART_CORNER := 20.0         # m between one that comes to the corner it turns off the street at and one that left there: they pass in their lanes


## a point s m along a cart's leg: [where, which way on, the stretch it is in]; past its end straight on
static func _on_leg(pts: Array, s: float) -> Array:
	var i := 0
	while i < pts.size() - 2 and s >= (pts[i] as Vector2).distance_to(pts[i + 1]):
		s -= (pts[i] as Vector2).distance_to(pts[i + 1])
		i += 1
	var d := ((pts[i + 1] as Vector2) - (pts[i] as Vector2)).normalized()
	return [(pts[i] as Vector2) + d * s, d, i]


## a cart's pose at time t: {pos: the middle of its axle, yaw, moving: is it on its way, dir, hand: where its carter is, face: the way they
## look, led: do they walk with it (on its way, and round it when it is turned)}
func cart_pose(ct: Dictionary, t: float) -> Dictionary:
	var at := {"end": ct["bay"]}          # (it stands at the last place it stopped, its bay when free)
	for l: Dictionary in ct["legs"]:
		var gone := t - float(l["t0"])
		if gone < 0.0:
			if l.has("turn") and gone > -float(l["turn"]["min"]):
				var T: Dictionary = l["turn"]
				var k := 1.0 + gone / float(T["min"])
				var out := (T["was"] as Vector2).rotated(float(T["by"]) * k).normalized()
				var to := out.rotated(signf(T["by"]) * 0.5)          # (half to where they step, half before them)
				return {"pos": l["pts"][0], "yaw": atan2(out.x, out.y), "moving": false, "dir": out, "led": true,
					"hand": (l["pts"][0] as Vector2) + out * lerpf((T["was"] as Vector2).length(), T["off"], k), "face": atan2(to.x, to.y)}
			break
		if t < float(l["t1"]):
			var on := _on_leg(l["pts"], gone * CART_M_MIN)
			var by := _on_leg(l["pts"], gone * CART_M_MIN + CART_HAND)
			var bar: Vector2 = by[0] - on[0]
			return {"pos": on[0], "yaw": atan2(bar.x, bar.y), "moving": true, "dir": on[1], "led": true, "hand": by[0], "face": atan2(by[1].x, by[1].y)}
		at = l
	var yaw := float(at.get("end_yaw", 0.0))
	var f := Vector2(sin(yaw), cos(yaw))
	return {"pos": at["end"], "yaw": yaw, "moving": false, "dir": f, "led": false, "hand": at.get("hand", (at["end"] as Vector2) + f * CART_HAND), "face": yaw}


## a cart's way from one point to another, from t0 on: {pts, t0, t1, to, off: the minutes it is off the street at its end, end, end_yaw,
## hand}, {} when there is none. On the streets it keeps to its lane (going over to it and back between two corners), on the way to a door
## to the middle. There the carter comes to the end of the way, and the cart stops behind
func _cart_leg(from: Vector2, to: Vector2, t0: float) -> Dictionary:
	var by := cart_route(from, to)
	if by.is_empty():
		return {}
	var on := _cart_end(to)
	var mid: Array = (_cart_end(from)[1] as Array).duplicate()
	mid.reverse()
	var off := mid.size()                                          # (where the first of the streets' nodes is)
	mid.append_array(by.map(func(u: int) -> Vector2: return nav_pts[u]) + (on[1] as Array))
	if mid.size() == 1:                                            # (it is there)
		mid.append(mid[0])
	var first: int = mid.size() - (on[1] as Array).size()          # (and the first point of the way up to the door)
	var pts: Array = mid.duplicate()
	var L := 0.0
	var street := 0.0
	for i in range(1, mid.size()):
		if i > off and i < off + by.size() - 1:
			var side := _right((mid[i] - mid[i - 1]).normalized() + (mid[i + 1] - mid[i]).normalized())
			pts[i] = mid[i] + side * minf(_lane_for(by[i - off - 1], by[i - off]), _lane_for(by[i - off], by[i - off + 1]))
		L += (pts[i] as Vector2).distance_to(pts[i - 1])
		if i < first:
			street = L
	var run := maxf(0.0, L - (CART_HAND if on[2] else 0.0))
	var end := _on_leg(pts, run)
	var stop: Vector2 = (end[0] as Vector2).snappedf(0.01)
	var hand: Vector2 = _on_leg(pts, run + CART_HAND)[0]
	if on[2]:                                                      # (it goes out again the way it came in)
		var last := mini(end[2], first - 1)
		_cart_ends[stop] = [by[last - off], mid.slice(last + 1, end[2] + 1) + [stop], false, on[3]]
	return {"pts": pts, "t0": t0, "t1": t0 + run / CART_M_MIN, "to": to, "off": maxf(0.0, run - street) / CART_M_MIN,
		"end": stop, "end_yaw": atan2(hand.x - stop.x, hand.y - stop.y), "hand": hand}


## the leg of a cart that stands, put back by what comes before it: its carter walks round it, its shafts in their hands, till it is turned
## the way it is to go. At a door or a hoist's head they go by the side there is room on, else by the shorter
func _turn_cart(ct: Dictionary, leg: Dictionary) -> Dictionary:
	var at := cart_pose(ct, leg["t0"])
	var was: Vector2 = at["hand"] - at["pos"]
	var to: Vector2 = _on_leg(leg["pts"], CART_HAND)[0] - at["pos"]
	var by := was.angle_to(to)
	var side: float = _cart_end(at["pos"])[3]
	if by * side < 0.0 and absf(by) > PI * 0.5:
		by += side * TAU
	if absf(by) > 0.01:
		leg["turn"] = {"was": was, "by": by, "off": to.length(), "min": CART_TURN_MIN * absf(by) / PI}
		leg["t0"] = float(leg["t0"]) + float(leg["turn"]["min"])
		leg["t1"] = float(leg["t1"]) + float(leg["turn"]["min"])
	return leg


## a cart's legs from where it stands to each of some points in turn, with CART_LOAD_MIN between them ([] when there is no way). The start is
## put back until the cart has every stop to itself and keeps its headway (at most two hours)
func _cart_trip(ct: Dictionary, stops: Array) -> Array:
	var so_far := {"bay": ct["bay"], "legs": [(ct["legs"] as Array)[-1]]}
	var t := clock_min
	for to: Vector2 in stops:
		var leg := _cart_leg(cart_pose(so_far, t)["pos"], to, t)
		if leg.is_empty():
			return []
		(so_far["legs"] as Array).append(_turn_cart(so_far, leg))
		t = float(leg["t1"]) + CART_LOAD_MIN
	var trip: Array = (so_far["legs"] as Array).slice(1)
	var tries := 0
	while tries < 240 and _trip_clash(ct, trip):
		for leg: Dictionary in trip:
			leg["t0"] = float(leg["t0"]) + 0.5
			leg["t1"] = float(leg["t1"]) + 0.5
		tries += 1
	metrics["cart_delays"] = int(metrics.get("cart_delays", 0)) + tries
	return trip


## does a trip come to a stop while another cart has it (from when that one turns off the street for it till it is CART_CORNER past there on its
## way out), or within CART_HEADWAY of one going its way
func _trip_clash(ct: Dictionary, trip: Array) -> bool:
	for o: Dictionary in carts:
		if int(o["i"]) == int(ct["i"]):
			continue
		var legs: Array = o["legs"]
		for i in trip.size() - 1:
			for k in legs.size() - 1:
				var gap := float(legs[k]["off"]) + float(trip[i]["off"]) + CART_CORNER / CART_M_MIN
				if legs[k]["to"] == trip[i]["to"] and float(trip[i]["t1"]) - gap < float(legs[k + 1]["t0"]) and float(legs[k]["t1"]) - gap < float(trip[i + 1]["t0"]):
					return true
	return trip.any(func(leg: Dictionary) -> bool: return _headway_clash(ct, leg))


## the dispatcher: a free cart with its carter at work takes the job with most waiting (a hoist head's goods up to the
## stores, or what the ships want down to a hoist head)
func _tick_carts() -> void:
	for ct_v: Variant in carts:
		var ct: Dictionary = ct_v
		var c := _cit(str(ct["carter"]))
		if not (ct["job"] as Dictionary).is_empty():
			_cart_progress(ct)
			continue
		if clock_min < float(ct["t_free"]) or c.is_empty() or bool(c.get("dead", false)) or alarm:
			continue
		if not (str(c["act"]) == "WORK" and str(c["place"]) == str(ct["yard"]) and clock_min >= float(c["t1"])):
			continue
		var job := _cart_job()
		if job.is_empty():
			continue
		_cart_start(ct, c, job)


func _cart_job() -> Dictionary:
	var best: Dictionary = {}
	var bq := 9.0
	for h_v: Variant in hoists:
		var head: Dictionary = places[(h_v as Dictionary)["head"]]
		var left := {}                                             # (store -> what waits to go there that no cart comes for)
		for g: String in (head["stock"] as Dictionary):
			if not down_orders.has(g) or float(down_orders[g]) <= 0.0:
				var to := _up_to(g)
				left[to] = float(left.get(to, -float((head.get("cart_claim", {}) as Dictionary).get(to, 0.0)))) + float((head["stock"] as Dictionary)[g])
		for to: String in left:
			if float(left[to]) > bq:
				bq = left[to]
				best = {"kind": "up", "from": head["id"], "to": to}
	for g: String in down_orders:
		var want: float = float(down_orders[g]) - float(_down_claimed.get(g, 0.0))
		if want < 5.0:
			continue
		var src := _store_for(g, "rim")
		if src.is_empty() or float((src["stock"] as Dictionary).get(g, 0.0)) < 1.0 or str(src["tier"]) != "rim":
			continue
		if want > bq:
			bq = want
			best = {"kind": "down", "from": src["id"], "good": g}
	return best


## where a good goes from a hoist's head: food to the granary, the rest to the strongroom (one of the two a trip)
func _up_to(g: String) -> String:
	return _granary_id if food.has(g) and _granary_id != "" else _rimwh_id


var _down_claimed := {}


## a job's claim on what it is to carry, made (by 1.0) or given back (by -1.0)
func _claim(job: Dictionary, by: float) -> void:
	var all: Dictionary = (places[job["from"]] as Dictionary).get_or_add("cart_claim", {}) if str(job["kind"]) == "up" else _down_claimed
	var what: String = str(job["to"] if str(job["kind"]) == "up" else job["good"])
	all[what] = maxf(0.0, float(all.get(what, 0.0)) + by * CART_CAP)


func _cart_start(ct: Dictionary, c: Dictionary, job: Dictionary) -> void:
	var from: Dictionary = places[job["from"]]
	if str(job["kind"]) == "down":
		var best := ""
		var bd := 1e18
		for h_v: Variant in hoists:
			var hd: Dictionary = places[(h_v as Dictionary)["head"]]
			var d: float = (hd["door"] as Vector2).distance_to(from["door"])
			if d < bd:
				bd = d
				best = hd["id"]
		job["to"] = best
	var trip := _cart_trip(ct, [from["door"], (places[job["to"]] as Dictionary)["door"], ct["bay"]])
	if trip.is_empty():
		# (no way clear of the lots: the job left)
		ct["t_free"] = clock_min + 30.0
		metrics["cart_no_way"] = int(metrics.get("cart_no_way", 0)) + 1
		metrics["cart_no_way_at"] = "%s from %s to %s start %s" % [str(job["kind"]), str(job["from"]), str(job["to"]), str(cart_pose(ct, clock_min)["pos"])]
		return
	_claim(job, 1.0)
	ct["legs"] = [(ct["legs"] as Array)[-1]] + trip                # (till then it stands as it was left)
	ct["job"] = job
	job["stage"] = "to_load"
	job["t_next"] = float(trip[0]["t1"]) + CART_LOAD_MIN
	c["cart_busy"] = true
	_assign(c, str(ct["yard"]), "CART", float(job["t_next"]) - clock_min)


func _cart_progress(ct: Dictionary) -> void:
	var job: Dictionary = ct["job"]
	if clock_min < float(job["t_next"]):
		return
	var c := _cit(str(ct["carter"]))
	var legs: Array = ct["legs"]
	if str(job["stage"]) == "to_load":
		var from: Dictionary = places[job["from"]]
		var room := CART_CAP
		_claim(job, -1.0)
		if str(job["kind"]) == "up":
			for g: String in (from["stock"] as Dictionary).keys():
				var q: float = minf(float((from["stock"] as Dictionary)[g]), room)
				if q <= 0.0 or _up_to(g) != job["to"] or (down_orders.has(g) and float(down_orders[g]) > 0.0):
					continue
				(from["stock"] as Dictionary)[g] = float((from["stock"] as Dictionary)[g]) - q
				(ct["load"] as Dictionary)[g] = float((ct["load"] as Dictionary).get(g, 0.0)) + q
				room -= q
		else:
			var g2: String = str(job["good"])
			var q2: float = minf(minf(float((from["stock"] as Dictionary).get(g2, 0.0)), room), float(down_orders.get(g2, 0.0)))
			if q2 > 0.0:
				(from["stock"] as Dictionary)[g2] = float((from["stock"] as Dictionary)[g2]) - q2
				(ct["load"] as Dictionary)[g2] = q2
		var inv := get_citizen_inventory(int(c["idx"])) if not c.is_empty() else null
		if inv != null:
			for g3: String in (ct["load"] as Dictionary):
				inv.call("add_bulk", item_of(g3), float((ct["load"] as Dictionary)[g3]))
			for g4: String in (ct["load"] as Dictionary):
				inv.call("remove_bulk", item_of(g4), float((ct["load"] as Dictionary)[g4]))   # (the cart carries it, not his back)
		job["stage"] = "to_drop"
		job["t_next"] = float(legs[-2]["t1"]) + CART_LOAD_MIN
		if not c.is_empty():
			_assign(c, str(ct["yard"]), "CART", float(job["t_next"]) - clock_min)
	elif str(job["stage"]) == "to_drop":
		var to2: Dictionary = places[job["to"]]
		_add_into(to2["stock"], ct["load"])
		ct["load"] = {}
		job["stage"] = "home"
		job["t_next"] = float(legs[-1]["t1"])
		if not c.is_empty():
			_assign(c, str(ct["yard"]), "CART", float(job["t_next"]) - clock_min)
	else:
		ct["job"] = {}
		ct["t_free"] = clock_min + 2.0
		ct["trips"] = int(ct["trips"]) + 1
		metrics["cart_trips"] += 1
		# (the old legs kept a day for the audit, the cart parked at its bay)
		var hist: Array = ct.get("hist", [])
		hist.append_array(legs)
		while not hist.is_empty() and float((hist[0] as Dictionary)["t1"]) < clock_min - 1500.0:
			hist.pop_front()
		ct["hist"] = hist
		ct["legs"] = [_parked(ct["bay"], legs[-1]["end_yaw"])]
		if not c.is_empty():
			c.erase("cart_busy")
			_choose_task(c)


## would this leg bring the cart within CART_HEADWAY of another cart going the same way (looked at again as soon as they could be so near)
func _headway_clash(ct: Dictionary, leg: Dictionary) -> bool:
	for o: Dictionary in carts:
		if int(o["i"]) == int(ct["i"]):
			continue
		for l: Dictionary in o["legs"]:
			var t := maxf(leg["t0"], l["t0"])
			while t < minf(leg["t1"], l["t1"]):
				var me := _on_leg(leg["pts"], (t - float(leg["t0"])) * CART_M_MIN)
				var it := _on_leg(l["pts"], (t - float(l["t0"])) * CART_M_MIN)
				var apart := (me[0] as Vector2).distance_to(it[0])
				if apart < CART_HEADWAY and (me[1] as Vector2).dot(it[1]) > 0.3:
					return true
				t += maxf(0.01, (apart - CART_HEADWAY) * 0.5 / CART_M_MIN)
	return false


## the carts' sequential headway and their clips with the lots over a window (sampled; the test's and the HUD's measure)
func cart_audit(t0: float, t1: float, step: float = 0.04) -> Dictionary:
	var min_sep := 1e9
	var clips := 0
	var samples := 0
	var by_lot := {}
	var where := {}
	var t := t0
	var probes: Array = []
	for ct_v: Variant in carts:
		var ct: Dictionary = ct_v
		var all: Array = (ct.get("hist", []) as Array).duplicate()
		all.append_array(ct["legs"])
		probes.append({"legs": all, "bay": ct["bay"]})
	while t <= t1:
		var poses: Array = []
		for pr_v: Variant in probes:
			poses.append(cart_pose(pr_v as Dictionary, t))
		for i in range(poses.size()):
			var a: Dictionary = poses[i]
			if bool(a["moving"]):
				samples += 1
				var hit := building_clip_lot(a["pos"])
				if hit != "":
					clips += 1
					by_lot[hit] = int(by_lot.get(hit, 0)) + 1
					if not where.has(hit):
						where[hit] = a["pos"]
			for j in range(i + 1, poses.size()):
				var b: Dictionary = poses[j]
				if bool(a["moving"]) and bool(b["moving"]) and (a["dir"] as Vector2).dot(b["dir"]) > 0.3:
					min_sep = minf(min_sep, (a["pos"] as Vector2).distance_to(b["pos"]))
		t += step
	return {"min_sep": min_sep, "clips": clips, "samples": samples, "by_lot": by_lot, "where": where}


# ================================================================================================================ the landings
## The Eternal State's censorate: a revenue cutter off the sound with a boarding party come for the Ring's ledgers (Esper's
## band and raid, turned to the sea). A landing is one record with every time fixed when it is made:
##   t_ride      the cutter leaves its offing outside the jaws
##   t_spot      the Seamount-Watch sees her sails 2 km out: the gong. Everyone on the quay not of the defence goes home
##               (up the stair and the hoists for the rim's); the hoist crews man the line at the hoist feet; the Ring's
##               guards sally (those on watch at once, the rest 9 minutes behind)
##   t_shut      the chain boom is winched taut behind her (she is in: the boom shuts the throat on her way out)
##   t_dismount  she comes alongside the quay's edge and the boarders go ashore
##   t_contact   they reach the manifest shed: the outcome is the defence there against the party (R2's four words):
##               broken (>= 1.6x): a quarter of the boarders fall, the Council pays its bounty;  passed (1.0-1.6x): they
##               see the quay held and put off;  tolled (0.6-1.0x): they seize one store's contraband and the ledgers;
##               mauled (< 0.6x): every store at the target, the ledgers, and the shed fired
## What is taken is booked `stolen`. The turncoat officer's venture (from_v given): his men come by land from the vault
## through the passage, on foot, with the player.
const RIDE_M_MIN := 180.0         # the cutter, under oars and sail
const RUN_M_MIN := 150.0
const SPOT_M := 2000.0
const DISMOUNT_M := 30.0
const ALL_CLEAR_MIN := 20.0
const RAIDER_GAP := 1.6
const RAIDER_SIDE := 1.2

var band := {}
var raid := {}
signal hero_recruited(ci: int)
signal body_made(fallen: Node3D, body: Node3D)
signal raid_struck(raid: Dictionary)
var rigo_joined := false
var kamal_joined := false
var sided := ""
const KAMAL_I := 100000
var cut_shares := 1.5
var fight_side := "town"
var raid_camp := Vector2.ZERO
var raids: Array = []
var alarm := false
var gates_open := true
var _planned_days := {}
var _target_lot := ""


func _setup_band() -> void:
	band = {"id": "et_censorate", "name": "the Censorate's revenue cutter", "riders": 40, "riders_now": 40, "strength": 6.0, "pDay": 0.16,
		"cooldownDays": 4, "wants": ["uncensored_books", "spider_silk", "jade", "ria_amber", "celadon", "paktong", "circuit_glass", "superconductors"],
		"bounty": 10.0, "tollShare": 0.15, "maulShare": 0.35, "targets": {"train": 0.3}, "camp_v": Vector2(520.0, -760.0),
		"offing": Vector2(0.0, 1100.0), "next_ok_day": -1, "last_raid_min": -1e9, "killed": 0, "ledgers_lost": 0}
	# the manifest shed (the Kettle's hoist-tally and prize-manifest house): where the ledgers are
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if p.has("lot") and str((p["lot"] as Dictionary).get("key", "")) == "et_customs_house" and str(p["tier"]) == "cove":
			_target_lot = id
			break
	if _target_lot == "":
		_target_lot = _quay_id
	# the turncoat's meeting place: the vault's wharf, at the passage's end (his men came in through the bolt-hole)
	raid_camp = Vector2(-245.0, -5.0)
	for n_v: Variant in ((tune.get("nav", {}) as Dictionary).get("nodes", []) as Array):
		if str((n_v as Dictionary)["id"]) == "vault_d7_wharf":
			raid_camp = Vector2(float((n_v as Dictionary)["x"]), float((n_v as Dictionary)["z"])) + Vector2(-4.0, 3.0)
	# his men round him, and he on the side toward the quay: five and one
	_camp = []
	for k in range(CAMP_MEN):
		_camp.append(_camp_place(raid_camp + Vector2.from_angle(float(k) / float(CAMP_MEN) * TAU + 0.4) * 2.6))
	_camp.append(_camp_place(raid_camp + (Vector2(-135.0, -125.0) - raid_camp).normalized() * 2.2))
	if footing != null:
		for k in _camp.size():                        # (nobody else stands there)
			_stand.get_or_add(Vector2i((_camp[k] / 0.7).floor()), {})["band.camp.%d" % k] = _camp[k]


var _camp: Array = []             # where the band's men stand, and last the turncoat


## a place at the wharf for one of the band: on its deck, clear of the others (the camp's middle lies a step off it)
func _camp_place(at: Vector2) -> Vector2:
	return at if footing == null else footing.stand(at, CAMP_Y, 12.0, _camp)


func _plan_raid_day(day: int) -> void:
	if band.is_empty() or _planned_days.has(day) or not raid.is_empty() or not landings_enabled:
		return
	_planned_days[day] = true
	if day < int(band["next_ok_day"]) or not raid_day(day):
		return
	var dawn: bool = _h(day, 403) < 0.5
	var hr: float = 5.5 + 1.5 * _h(day, 402) if dawn else 15.0 + 3.0 * _h(day, 404)
	var t_contact: float = float(day) * 1440.0 + hr * 60.0
	if t_contact < clock_min + 60.0:
		return
	make_raid("train" if _h(day, 405) < 0.3 else "fields", t_contact)


func raid_day(day: int) -> bool:
	return not band.is_empty() and _h(day, 401) < float(band["pDay"])


func raid_calendar(d0: int, n: int) -> Array:
	var out: Array = []
	var next_ok := -1
	for d in range(d0, d0 + n):
		if d >= next_ok and raid_day(d):
			out.append(d)
			next_ok = d + int(band["cooldownDays"])
	return out


## a landing, now or later: target "fields" (Esper's word) or "quay": the manifest shed; "train" or "ship": a Ring ship
## coming in through the throat. `from_v` given: on foot from there (the turncoat's men). -> the record ({} none)
func make_raid(target: String, t_contact: float, from_v: Vector2 = Vector2.INF) -> Dictionary:
	if band.is_empty() or not raid.is_empty():
		return {}
	var by_land: bool = from_v.is_finite()
	var r := {"id": "bp.raid.%d" % raids.size(), "band": band["id"], "target": "quay", "t_contact": t_contact, "plots": [], "cv": "",
		"riders": int(band["riders_now"]), "state": "planned", "take": {}, "burnt": [], "outcome": "", "outside_at_shut": -1, "booked": false, "by_land": by_land}
	var tp: Vector2 = (places[_target_lot] as Dictionary)["door"]
	var landing := Vector2(clampf(tp.x, -240.0, 240.0), -100.0)
	if (target == "train" or target == "ship") and not by_land:
		for sh_v: Variant in ships:
			var sh: Dictionary = sh_v
			if str(sh["state"]) != "coming" or float(sh["t_arrive"]) < t_contact + 2.0:
				continue
			var po := _ship_pos(sh, t_contact)
			if bool(po.get("on", false)) and (po["pos"] as Vector2).y > 150.0:
				r["cv"] = sh["id"]
				r["target"] = "ship"
				tp = po["pos"]
				landing = tp + Vector2(0, 40)
				break
	if str(r["target"]) == "quay":
		# (the shed with the ledgers, the quay, and the vault where the Ring keeps what the Censorate calls contraband)
		r["plots"] = [_target_lot, _quay_id] + ([_vault_id] if _vault_id != "" else [])
	r["target_pt"] = tp
	var route: Array
	if by_land:
		route = [from_v]
		var rr := find_route(from_v, tp, "cove", "cove")
		route = rr["pts"]
		r["dismount_pt"] = from_v
	else:
		var off: Vector2 = band["offing"]
		route = [off, THROAT + Vector2(0, 80), THROAT, THROAT + Vector2(0, -90), landing]
		r["dismount_pt"] = landing
	var L := 0.0
	for i in range(route.size() - 1):
		L += (route[i] as Vector2).distance_to(route[i + 1])
	r["route"] = route
	r["from_v"] = route[0]
	var run_m: float = (r["dismount_pt"] as Vector2).distance_to(tp) if not by_land else L
	r["t_dismount"] = t_contact - run_m / RUN_M_MIN
	r["t_ride"] = float(r["t_dismount"]) - (0.0 if by_land else L / RIDE_M_MIN)
	r["t_spot"] = maxf(float(r["t_ride"]), float(r["t_dismount"]) - (minf(SPOT_M, L) / RIDE_M_MIN if not by_land else 6.0))
	r["t_shut"] = float(r["t_spot"]) + 3.0
	r["t_end"] = t_contact + 20.0
	r["t_clear"] = float(r["t_end"]) + ALL_CLEAR_MIN
	r["t_gone"] = maxf(float(r["t_end"]) + run_m / RUN_M_MIN + (0.0 if by_land else L / RIDE_M_MIN), float(r["t_clear"]) + 2.0)
	# the guards' line between the shed and the water, the hoist crews' line along the quay before the hoists
	var tgt: Dictionary = places["bp.raid.target"]
	var seaward: Vector2 = ((r["dismount_pt"] as Vector2) - tp).normalized() if not by_land else (from_v - tp).normalized()
	if seaward.length() < 0.5:
		seaward = Vector2(0, 1)
	var line: Vector2 = tp + seaward * 9.0
	tgt["door"] = line
	tgt["centre"] = line
	tgt["spots"] = []
	tgt["taken"] = {}
	tgt["look"] = r["dismount_pt"]
	var side := seaward.orthogonal()
	for k in range(30):
		(tgt["spots"] as Array).append(line + side * (float(k) - 14.5) * 2.0 + seaward * (0.0 if k % 2 == 0 else 2.6))
	var wl: Dictionary = places["bp.raid.wall"]
	wl["spots"] = []
	wl["taken"] = {}
	var wp: Vector2 = tp - seaward * 14.0
	wl["door"] = wp
	wl["centre"] = wp
	wl["look"] = r["dismount_pt"]
	for k in range(30):
		(wl["spots"] as Array).append(wp + side * (float(k) - 14.5) * 2.0)
	raid = r
	raids.append(r)
	return r


func _combatant(c: Dictionary) -> bool:
	return (str(c["role"]) == "guard" or (str(c["role"]) == "bp_rigger" and str(c.get("shift", "day")) != "x")) and not bool(c.get("dead", false)) and str(c["age"]) == "adult"


## a citizen's task while the gong is up (true when handled): the cove's guards sally, its hoist crews hold the line, the
## rest of the quay goes home (the rim's people go on with their day)
func _raid_task(c: Dictionary) -> bool:
	if not alarm or raid.is_empty() or bool(c.get("dead", false)) or bool(c.get("in_party", false)):
		return false
	var until: float = float(raid["t_clear"]) - clock_min
	if until <= 0.0:
		return false
	var role: String = str(c["role"])
	var home_tier: String = str((places[c["home"]] as Dictionary)["tier"])
	var work_tier: String = str((places[c["work"]] as Dictionary)["tier"]) if str(c["work"]) != "" else home_tier
	if role == "guard" and (work_tier == "cove" or home_tier == "cove") and str(c["age"]) == "adult":
		var on_watch: bool = str(c["place"]) == str(c["work"]) and str(c["act"]) == "WORK"
		if not on_watch and not c.has("muster_at"):
			c["muster_at"] = clock_min + 9.0
		if clock_min < float(c.get("muster_at", clock_min)):
			_assign(c, str(c["home"]), "MUSTER", float(c["muster_at"]) - clock_min)
			return true
		_assign(c, "bp.raid.target", "SALLY", maxf(1.0, float(raid["t_end"]) + 8.0 - clock_min), RUN_M_MIN)
		return true
	if role == "bp_rigger" and work_tier == "cove" and str(c["age"]) == "adult" and (str(c["act"]) in ["WORK", "LOAD", "UNLOAD", "DEFEND"]):
		_assign(c, "bp.raid.wall", "DEFEND", until, RUN_M_MIN)
		return true
	var at_tier: String = str((places.get(str(c["place"]), places[c["home"]]) as Dictionary)["tier"])
	if at_tier == "cove" or home_tier == "cove":
		_assign(c, str(c["home"]), "SHELTER", until, RUN_M_MIN)
		return true
	return false


func _sound_bell() -> void:
	alarm = true
	raid["state"] = "alarm"
	metrics["bells"] = int(metrics.get("bells", 0)) + 1
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		c.erase("muster_at")
		_raid_task(c)
	_news_event("landing_seen", {"topic": "censorate:landing"}, "l:landing:%s" % str(raid["id"]), _witnesses_at_cove())


func _set_gates(open: bool) -> void:
	gates_open = open
	if town != null and town.has_method("set_boom"):
		town.call("set_boom", not open)
	elif town != null and town.has_method("open_gates"):
		town.call("open_gates", open)


func _defence() -> Dictionary:
	var guards := 0
	var crews := 0
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) == "SALLY" and clock_min >= float(c["t1"]) - 4.0:
			guards += 1
		elif str(c["act"]) == "DEFEND" and clock_min >= float(c["t1"]):
			crews += 1
	var party_n := 0
	if fight_party != null and fight_side == "town":
		party_n = (fight_party.get("members") as Array).size() if fight_party.get("members") != null else 0
	var d: float = 1.0 * float(guards) + 0.5 * float(crews) + 2.0 * float(party_n)
	var a: float = float(raid["riders"]) * float(band.get("strength", 5)) / 5.0
	if fight_side == "raiders" and fight_party != null:
		a += 2.0 * float((fight_party.get("members") as Array).size() if fight_party.get("members") != null else 0)
	return {"lancers": guards, "militia": crews, "escort": party_n, "defence": d, "attack": a}


func _strike() -> void:
	var dv := _defence()
	var ratio: float = float(dv["defence"]) / maxf(1.0, float(dv["attack"])) * (0.75 + 0.5 * _h(raids.size(), 407))
	var outcome := "mauled"
	if ratio >= 1.6:
		outcome = "broken"
	elif ratio >= 1.0:
		outcome = "passed"
	elif ratio >= 0.6:
		outcome = "tolled"
	if raid.has("force_outcome"):
		outcome = str(raid["force_outcome"])
	raid["outcome"] = outcome
	raid["defence"] = dv
	raid["ratio"] = ratio
	var wants: Array = band["wants"]
	var take: Dictionary = raid["take"]
	if outcome == "tolled" or outcome == "mauled":
		raid["ledgers"] = true
		band["ledgers_lost"] = int(band["ledgers_lost"]) + 1
		if str(raid["target"]) == "quay":
			# (tolled: the one store richest in what they want; mauled: all of them)
			var from_plots: Array = raid["plots"]
			if outcome != "mauled":
				var richest := ""
				var rq := -1.0
				for pid_v: Variant in (raid["plots"] as Array):
					var have := 0.0
					for g: String in wants:
						have += float(((places[str(pid_v)] as Dictionary)["stock"] as Dictionary).get(g, 0.0)) if places.has(str(pid_v)) else 0.0
					if have > rq:
						rq = have
						richest = str(pid_v)
				from_plots = [richest]
			for pid_v: Variant in from_plots:
				if not places.has(str(pid_v)):
					continue
				var st: Dictionary = (places[str(pid_v)] as Dictionary)["stock"]
				var share: float = float(band["maulShare"]) if outcome == "mauled" else float(band["tollShare"]) * 2.0
				for g: String in wants:
					var q: float = float(st.get(g, 0.0)) * share
					if q > 0.0:
						st[g] = float(st[g]) - q
						take[g] = float(take.get(g, 0.0)) + q
						_book("stolen", g, q)
			if outcome == "mauled":
				var fid: String = str((raid["plots"] as Array)[0])
				if town != null and town.has_method("burn_lot"):
					town.call("burn_lot", fid)
				(places[fid] as Dictionary)["burnt"] = true
				(raid["burnt"] as Array).append(fid)
		else:
			for sh_v: Variant in ships:
				var sh: Dictionary = sh_v
				if str(sh["id"]) != str(raid["cv"]):
					continue
				var share2: float = float(band["maulShare"]) if outcome == "mauled" else float(band["tollShare"])
				for g: String in (sh["cargo"] as Dictionary).keys():
					var q2: float = float((sh["cargo"] as Dictionary)[g]) * share2
					(sh["cargo"] as Dictionary)[g] = float((sh["cargo"] as Dictionary)[g]) - q2
					take[g] = float(take.get(g, 0.0)) + q2
					if str(sh["state"]) == "here":
						_book("stolen", g, q2)
				raid["train_loss_off_books"] = str(sh["state"]) != "here"
	elif outcome == "broken":
		var killed: int = maxi(1, int(raid["live_killed"])) if raid.has("live_killed") else maxi(1, int(round(float(raid["riders"]) * (0.18 + 0.14 * _h(raids.size(), 409)))))
		band["riders_now"] = maxi(8, int(band["riders_now"]) - killed)
		band["killed"] = int(band["killed"]) + killed
		var bounty: float = float(killed) * float(band.get("bounty", 10))
		money["treasury"] = float(money["treasury"]) + bounty
		money["imported"] = float(money["imported"]) + bounty
		raid["killed"] = killed
		raid["bounty"] = bounty
		if dead_layer != null and not raid.has("live"):
			var tp0: Vector2 = raid["target_pt"]
			var away: Vector2 = ((raid["dismount_pt"] as Vector2) - tp0).normalized()
			if away.length() < 0.5:
				away = Vector2(0, 1)
			for k in range(killed):
				var at: Vector2 = tp0 + away * (4.0 + 10.0 * _h(raids.size(), 410 + k)) + away.orthogonal() * (float(k) - float(killed) * 0.5) * 2.4
				dead_layer.call("unseen", "A boarder of %s" % str(band["name"]), "enemy", at, "%s.rider.%d" % [raid["id"], k])
	if outcome == "passed":
		raid["t_end"] = float(raid["t_dismount"]) + 1.0
		raid["t_clear"] = float(raid["t_end"]) + ALL_CLEAR_MIN
	metrics["raids_" + outcome] = int(metrics.get("raids_" + outcome, 0)) + 1
	_news_event("landing", {"outcome": {"broken": "the boarders were beaten off the quay", "passed": "they saw the quay held and put off",
		"tolled": "they seized a store and the ledgers", "mauled": "they took the ledgers and fired the manifest shed"}[outcome], "topic": "censorate:landing"},
		"l:landed:%s" % str(raid["id"]), _witnesses_at_cove())
	if unrest != null and outcome in ["tolled", "mauled"]:
		unrest.press("censorate", 0.25 if outcome == "mauled" else 0.12, "the Censorate at the door", "crackdown", "world", "eternal_state", clock_min + 3.0 * 1440.0)
	raid_struck.emit(raid)


func _tick_raid() -> void:
	if band.is_empty() or raid.is_empty():
		return
	var st: String = str(raid["state"])
	if st == "planned" and clock_min >= float(raid["t_spot"]):
		_sound_bell()
		st = "alarm"
	if st == "alarm" and gates_open and clock_min >= float(raid["t_shut"]) and not bool(raid["by_land"]):
		_set_gates(false)
		var outside := 0
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			if str(c["act"]) == "SHELTER" and clock_min < float(c["t1"]):
				outside += 1
		raid["outside_at_shut"] = outside
	if st == "alarm" and clock_min >= float(raid["t_dismount"]):
		if _fight_ready():
			raid["state"] = "fight"
			st = "fight"
		else:
			_strike()
			raid["state"] = "contact"
			st = "contact"
	if st == "fight" and _frames_live() and fight != null and bool(fight.get("active")):
		_hold_raid()
	elif st == "fight" and (not _frames_live() or clock_min >= float(raid["t_end"])):
		# nobody is watching any more (the frames stopped), or it was never joined
		fight_abort()
		st = "contact"
	if st == "contact" and clock_min >= float(raid["t_clear"]):
		raid["state"] = "over"
		alarm = false
		_set_gates(true)
		var day: int = int(float(raid["t_contact"]) / 1440.0)
		band["next_ok_day"] = day + int(band["cooldownDays"]) * (2 if str(raid["outcome"]) == "broken" else 1)
		band["last_raid_min"] = float(raid["t_contact"])
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			c.erase("muster_at")
			if str(c["act"]) in ["SHELTER", "DEFEND", "SALLY", "MUSTER"]:
				_choose_task(c)
	if str(raid["state"]) == "over" and clock_min >= float(raid["t_gone"]):
		raid = {}


## while a landing is fought for real it is not over: its end, and the all-clear and the way home after it, are kept ahead of
## the clock till the fight ends by itself (es_fight.gd: one side beaten, or its own time limit) and fight_result sets them
## anew. Everybody's tasks go by these: the boarders stay ashore, their cutter waits, the guards and crews hold the line
const HOLD_MIN := 1.0            # sim minutes ahead
func _hold_raid() -> void:
	var by: float = clock_min + HOLD_MIN - float(raid["t_end"])
	if by > 0.0:
		for k: String in ["t_end", "t_clear", "t_gone"]:
			raid[k] = float(raid[k]) + by


func _frames_live() -> bool:
	return _in_frame


func _fight_ready() -> bool:
	if not live_fights or crowd == null or not _frames_live() or raid.has("force_outcome"):
		return false
	if fight == null:
		fight = BpFight.new(self)
		fight.set("party", fight_party)
		fight.set("party_side", fight_side)
		(crowd.get_parent() if crowd.get_parent() != null else self).add_child(fight)
	return bool(fight.call("ready_for", raid))


func fight_result(outcome: String, killed: int, lancers_down: int = 0) -> void:
	if raid.is_empty() or str(raid["state"]) != "fight":
		return
	raid["force_outcome"] = outcome
	raid["live"] = true
	raid["live_killed"] = killed
	raid["lancers_down"] = lancers_down
	_strike()
	raid["state"] = "contact"
	raid["t_end"] = clock_min + 0.35
	raid["t_clear"] = float(raid["t_end"]) + ALL_CLEAR_MIN
	raid["t_gone"] = float(raid["t_clear"]) + 2.0
	metrics["raids_fought"] = int(metrics.get("raids_fought", 0)) + 1


## a raid that was to be fought for real is settled without that: nobody is watching any more, or the two sides never met.
## The fight lets go of everyone; one in which somebody has fallen is called as it stands (fight_result), else the raid is
## rolled after all
func fight_abort() -> void:
	if raid.is_empty() or str(raid["state"]) != "fight":
		return
	if fight != null and bool(fight.call("give_up")):
		return
	_strike()
	raid["state"] = "contact"


## one wounded in a fight that was given up: brought in, and at home till the all-clear
func bring_in(c: Dictionary) -> void:
	_assign(c, str(c["home"]), "SHELTER", maxf(1.0, float(raid["t_clear"]) - clock_min))
	_arrive_now(c)


func clock_cap() -> float:
	return float(fight.call("clock_cap")) if fight != null else INF


func band_about() -> bool:
	return not band.is_empty() and clock_min - float(band["last_raid_min"]) < 6.0 * 1440.0


## the cutter's pose: {pos, yaw, on, moving}
func cutter_pose() -> Dictionary:
	if raid.is_empty() or bool(raid.get("by_land", false)):
		return {"on": false}
	var t := clock_min
	var route: Array = raid["route"]
	var L := 0.0
	for i in range(route.size() - 1):
		L += (route[i] as Vector2).distance_to(route[i + 1])
	var s: float
	var back := false
	if t < float(raid["t_ride"]):
		return {"on": false}
	elif t < float(raid["t_dismount"]):
		s = (t - float(raid["t_ride"])) * RIDE_M_MIN
	elif t < float(raid["t_end"]) + DISMOUNT_M / RUN_M_MIN + 2.0:
		s = L
	else:
		s = L - (t - float(raid["t_end"]) - 2.0) * RIDE_M_MIN
		back = true
	if s < 0.0:
		return {"on": false}
	var acc := 0.0
	for i in range(route.size() - 1):
		var a: Vector2 = route[i]
		var b: Vector2 = route[i + 1]
		var sl: float = a.distance_to(b)
		if acc + sl >= s - 1e-6:
			var d: Vector2 = (b - a).normalized() * (-1.0 if back else 1.0)
			return {"pos": a.lerp(b, clampf((s - acc) / maxf(sl, 1e-6), 0.0, 1.0)), "yaw": atan2(d.x, d.y), "on": true, "moving": s < L - 1e-3}
		acc += sl
	return {"on": false}


var _by_land: Array = []          # where the turncoat's men wait at the wharf for the word


## the boarders: aboard the cutter (mounted), then ashore on foot to the shed and back (Esper's riders' shape)
func raider_actors() -> Array:
	var out: Array = []
	if raid.is_empty():
		return out
	var t := clock_min
	var dsm: Vector2 = raid["dismount_pt"]
	var tp: Vector2 = raid["target_pt"]
	var n: int = int(raid["riders"])
	var passed: bool = str(raid["outcome"]) == "passed"
	var by_land: bool = bool(raid.get("by_land", false))
	var run_m: float = dsm.distance_to(tp) if not by_land else 0.0
	var t_back: float = float(raid["t_end"]) + run_m / RUN_M_MIN
	var dir_in: Vector2 = (tp - dsm).normalized() if dsm.distance_to(tp) > 0.5 else Vector2(0, -1)
	var side: Vector2 = dir_in.orthogonal()
	var fell: Dictionary = raid.get("down", {})
	var cp := cutter_pose()
	for k in range(n):
		if fell.has(k):
			continue
		var back: float = float(k / 4) * RAIDER_GAP
		var lat: float = (float(k % 4) - 1.5) * RAIDER_SIDE
		var e := {"id": "%s.rider.%d" % [raid["id"], k], "group": "raider"}
		if t < float(raid["t_dismount"]) or (not passed and t >= t_back) or (passed and t >= float(raid["t_dismount"]) + 1.0):
			if by_land and t >= float(raid["t_dismount"]) - 30.0 and t < float(raid["t_dismount"]):
				# (the turncoat's men waiting at the wharf for the word)
				if k >= _by_land.size():
					var at := raid_camp + Vector2(float(k % 6) * 1.3, float(k / 6) * 1.3 + 2.0)
					_by_land.append(at if footing == null else footing.stand(at, CAMP_Y, 12.0, _by_land + _camp.slice(-1)))
				e["pos"] = _by_land[k]
				e["y"] = CAMP_Y
				e["yaw"] = 0.0
				e["moving"] = false
				e["mounted"] = false
				out.append(e)
				continue
			if not bool(cp.get("on", false)):
				continue
			e["pos"] = (cp["pos"] as Vector2) + Vector2(lat * 0.6, -back * 0.5).rotated(-float(cp["yaw"]))
			e["yaw"] = float(cp["yaw"])
			e["moving"] = false
			e["mounted"] = true          # (aboard: drawn as the cutter's crew, not on foot)
		else:
			var spot: Vector2 = tp + side * (float(k) - float(n) * 0.5) * 1.6 - dir_in * float(k % 3) * 1.6
			var start: Vector2 = dsm + side * lat - dir_in * back * 0.3
			if by_land:
				start = _along(raid["route"], float(k) * 1.4)
			var t_run: float = maxf(0.2, (float(raid["t_contact"]) - float(raid["t_dismount"])))
			if t < float(raid["t_contact"]):
				var f: float = clampf((t - float(raid["t_dismount"])) / t_run, 0.0, 1.0)
				e["pos"] = _along(raid["route"], f * _route_len(raid["route"])) + side * lat if by_land else start.lerp(spot, f)
				if by_land:
					e["y"] = nav_y[nearest_nav(e["pos"], "tunnel")]      # (the passage's height, along it)
				e["yaw"] = atan2(dir_in.x, dir_in.y)
				e["moving"] = true
			elif t < float(raid["t_end"]):
				e["pos"] = spot
				e["yaw"] = atan2(-dir_in.x, -dir_in.y) if str(raid["outcome"]) == "broken" else float(k) * 0.9
				e["moving"] = str(raid["outcome"]) == "broken"
			else:
				var f2: float = clampf((t - float(raid["t_end"])) / maxf(0.2, t_back - float(raid["t_end"])), 0.0, 1.0)
				e["pos"] = spot.lerp(start, f2)
				e["yaw"] = atan2(-dir_in.x, -dir_in.y)
				e["moving"] = true
			e["mounted"] = false
		out.append(e)
	return out


func _route_len(r: Array) -> float:
	var L := 0.0
	for i in range(r.size() - 1):
		L += (r[i] as Vector2).distance_to(r[i + 1])
	return L


func _along(r: Array, s: float) -> Vector2:
	var acc := 0.0
	for i in range(r.size() - 1):
		var a: Vector2 = r[i]
		var b: Vector2 = r[i + 1]
		var sl: float = a.distance_to(b)
		if acc + sl >= s:
			return a.lerp(b, clampf((s - acc) / maxf(sl, 1e-6), 0.0, 1.0))
		acc += sl
	return r[-1] if not r.is_empty() else Vector2.ZERO


func raid_report() -> Dictionary:
	var log: Array = []
	for r_v: Variant in raids:
		var r: Dictionary = r_v
		log.append({"id": r["id"], "target": r["target"], "outcome": r["outcome"], "take": r["take"], "burnt": r["burnt"], "killed": r.get("killed", 0),
			"bounty": r.get("bounty", 0.0), "ledgers": r.get("ledgers", false), "defence": r.get("defence", {}), "day": int(float(r["t_contact"]) / 1440.0)})
	return {"band": band.get("name", ""), "riders": band.get("riders_now", 0), "killed": band.get("killed", 0), "raids": log, "alarm": alarm, "gates_open": gates_open}


func _witnesses_at_cove() -> Array:
	var out: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) != "SLEEP" and str((places.get(str(c["place"]), {"tier": ""}) as Dictionary)["tier"]) == "cove":
			out.append(int(c["idx"]))
			if out.size() > 60:
				break
	return out


# ================================================================================================================ heat
const HEAT_SEEK := 0.6
const HEAT_BREAK := 0.75
const HEAT_EVERY := 20.0
const EXPOSURES := ["sun", "shade", "water", "indoors", "home", "hearth"]
const KIND_EXPOSURE := {"shop": "indoors", "works": "indoors", "store": "indoors", "market": "sun", "terrace": "sun", "harbor": "sun", "berth": "sun",
	"hoist": "sun", "raid": "sun", "shrine": "shade", "civic": "shade", "tavern": "hearth", "guard": "sun"}
var _heat_acc := 0.0


func exposure_of(c: Dictionary) -> String:
	if clock_min < float(c.get("t1", 0.0)):
		return "sun" if float(climate.sun_k(_hour_of(clock_min))) > 0.05 else "shade"
	if str(c["place"]) == str(c["home"]):
		return "home"
	var p: Dictionary = places.get(str(c["place"]), {})
	var kind: String = str(p.get("kind", "house"))
	if kind == "house":
		return "indoors"
	return str(KIND_EXPOSURE.get(kind, "sun" if bool(p.get("outdoor", false)) else "indoors"))


func _refresh_felt() -> void:
	var day: float = clock_min / 1440.0
	var hr: float = _hour_of(clock_min)
	for e: String in EXPOSURES:
		_felt[e] = float(climate.felt_c(day, hr, e))
	_felt["air"] = float(climate.air_c(day, hr))


func _tick_heat(dtm: float) -> void:
	if climate == null:
		return
	_heat_acc += dtm
	if _heat_acc < HEAT_EVERY:
		return
	var dt: float = _heat_acc
	_heat_acc = 0.0
	_refresh_felt()
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		var e: String = exposure_of(c)
		c["exposure"] = e
		var h0: float = float(c["heat"])
		var h: float = float(climate.step_heat(h0, float(_felt[e]), dt))
		c["heat"] = h
		if alarm or str(c["act"]) in ["COOL_OFF", "WARM_UP", "SLEEP", "CART", "LOAD", "UNLOAD"]:
			continue
		if (h >= HEAT_BREAK and h0 < HEAT_BREAK) or (h <= -HEAT_BREAK and h0 > -HEAT_BREAK):
			metrics["heat_breaks"] = int(metrics.get("heat_breaks", 0)) + 1
			_choose_task(c)


func _heat_task(c: Dictionary) -> bool:
	var h: float = float(c.get("heat", 0.0))
	if h >= HEAT_SEEK:
		var dest := _nearest_with("SOCIALIZE", c, str(c["home"])) if _h(int(c["seed"]), 61) < 0.3 else str(c["home"])
		_assign(c, dest, "COOL_OFF" if dest != str(c["home"]) else "REST", 45.0)
		metrics["cool_trips"] = int(metrics.get("cool_trips", 0)) + 1
		return true
	elif h <= -HEAT_SEEK:
		_assign(c, str(c["home"]), "WARM_UP", 45.0)
		metrics["warm_trips"] = int(metrics.get("warm_trips", 0)) + 1
		return true
	return false


func heat_summary() -> Dictionary:
	var hot := 0
	var cold := 0
	var struck := 0
	var cooling := 0
	for c_v: Variant in citizens:
		var h: float = float((c_v as Dictionary)["heat"])
		if h >= HEAT_SEEK:
			hot += 1
		if h <= -HEAT_SEEK:
			cold += 1
		if h >= 0.85:
			struck += 1
		if str((c_v as Dictionary)["act"]) in ["COOL_OFF", "WARM_UP"]:
			cooling += 1
	if _felt.is_empty() and climate != null:
		_refresh_felt()
	return {"air_c": float(_felt.get("air", 0.0)), "sun_c": float(_felt.get("sun", 0.0)), "hot": hot, "cold": cold, "struck": struck, "seeking": cooling,
		"year_day": float(climate.year_day(clock_min / 1440.0)) if climate != null else 0.0}


func heat_row(h: float, felt: float, where: String) -> Dictionary:
	return {"value": snappedf(h, 0.02), "label": EsperClimate.label(h), "air_c": snappedf(float(_felt.get("air", 0.0)), 0.5), "felt_c": snappedf(felt, 0.5), "where": where}


const EXPOSURE_WORDS := {"sun": "in the sun", "shade": "in shade", "water": "by the water", "indoors": "indoors", "home": "at home", "hearth": "by a fire"}
const ROLE_WORDS := {"bp_smith": "Nickel-steel crucible smith", "bp_collier": "Collier and coker", "bp_rigger": "Hoist-rigger", "bp_mariner": "Lugger mariner",
	"bp_terrace": "Wrack-terrace grower", "bp_factor": "Sea-factor", "bp_envoy": "Truce envoy factor", "bp_carter": "Rim cart hand", "guard": "Guard of the Ring", "household": "Keeps house"}


func get_citizen_status_data(ci: int) -> Dictionary:
	if ci < 0 or ci >= citizens.size():
		return {}
	var c: Dictionary = citizens[ci]
	_needs_now(c)
	var p: Dictionary = places.get(str(c["place"]), {})
	var pname: String = _place_name(p)
	var moving: bool = clock_min < float(c["t1"])
	var n: Dictionary = c["needs"]
	var hh := _hh(c)
	var e: String = str(c.get("exposure", "home"))
	if _felt.is_empty():
		_refresh_felt()
	var load_s := ""
	for g: String in (c["load"] as Dictionary):
		load_s += "%s%.0f %s" % [", " if load_s != "" else "", float((c["load"] as Dictionary)[g]), g.replace("_", " ")]
	var role_w: String = str(ROLE_WORDS.get(str(c["role"]), str((roles.get(str(c["role"]), {}) as Dictionary).get("name", str(c["role"]).capitalize()))))
	return {
		"kind": "npc", "citizen_idx": ci, "id": str(c["id"]), "badge": "SIM CITIZEN", "name": str(c["name"]),
		"subtitle": "%s · %s · %s" % [role_w, {"exile": "Unpainted exile", "creole": "Farport creole", "truce": "Truce envoy"}.get(str(c["cohort"]), ""), str(c["age"])],
		"activity_code": ("WALK -> " + str(c["act"])) if moving else str(c["act"]),
		"activity_text": ("Walking to %s (%s)" % [pname, str(c["act"]).to_lower().replace("_", " ")]) if moving else ("%s at %s" % [str(c["act"]).capitalize().replace("_", " "), pname])
			+ ((" · carrying " + load_s) if load_s != "" else ""),
		"household_summary": "%s · %d in the house · purse %.1f" % [str(hh["surname"]), (hh["members"] as Array).size(), float(hh["purse"])],
		"social_ties": [], "combat_summary": "", "combat_bars": [], "limbs": [],
		"need_bars": [
			{"label": "Food", "pct": snappedf(float(n["eat"]) * 100.0, 5.0)}, {"label": "Water", "pct": snappedf(float(n["drink"]) * 100.0, 5.0)},
			{"label": "Sleep", "pct": snappedf(float(n["sleep"]) * 100.0, 5.0)}, {"label": "Social", "pct": snappedf(float(n["social"]) * 100.0, 5.0)},
			{"label": "Rest", "pct": snappedf(float(n["rest"]) * 100.0, 5.0)}],
		"heat": heat_row(float(c["heat"]), float(_felt.get(e, 0.0)), str(EXPOSURE_WORDS.get(e, e))),
		"news": get_citizen_news_line(ci),
	}


func _place_name(p: Dictionary) -> String:
	if p.is_empty():
		return "?"
	if str(p.get("name", "")) != "":
		return str(p["name"])
	match str(p["kind"]):
		"house":
			return "a house"
		"terrace":
			return "the wrack terraces"
		"harbor", "berth":
			return "the Kettle quay"
		"guard":
			return "a guard post"
		"shrine":
			return "a lintel shrine"
		"tavern":
			return "a tea house"
		"raid":
			return "the quay"
	return str(p.get("key", "")).replace("et_", "the ").replace("_", " ")


# ================================================================================================================ the clock
func jump_to(day: float, hour: float) -> void:
	var t := day * 1440.0 + hour * 60.0
	if t < clock_min:
		clock_min = t
		if not raid.is_empty():
			raid = {}
			alarm = false
			_set_gates(true)
		_planned_days = {}
		_due = {}
		_due_cursor = int(floor(clock_min / SLICE_MIN))
		for c_v: Variant in citizens:
			(c_v as Dictionary)["nt"] = clock_min
			_choose_task(c_v as Dictionary)
			_arrive_now(c_v as Dictionary)
		return
	step_minutes(t - clock_min)


func _arrive_now(c: Dictionary) -> void:
	var walk: float = float(c["t1"]) - float(c["t0"])
	c["t0"] = clock_min
	c["t1"] = clock_min
	c["task_end"] = maxf(clock_min + 1.0, float(c["task_end"]) - walk)
	c["path"] = [c["spot"], c["spot"]]
	c["ts"] = PackedFloat32Array([clock_min, clock_min])
	var py: float = float((places.get(str(c["place"]), {}) as Dictionary).get("y", NAN))
	c["ys"] = [py, py]
	var tr: String = str((places.get(str(c["place"]), places[c["home"]]) as Dictionary)["tier"])
	c["ptiers"] = [tr, tr]
	c["on"] = PackedInt32Array([-1, -1])
	var within := int(bool((c["end"] as Dictionary).get("in", false)))
	c["in"] = PackedByteArray([within, within])
	_schedule(c)


func step_minutes(m: float) -> void:
	var left := m
	while left > 1e-6:
		var dtm: float = minf(SLICE_MIN, left)
		_slice(dtm)
		left -= dtm


func _slice(dtm: float) -> void:
	clock_min += dtm
	var u := Time.get_ticks_usec()
	var cur: int = int(floor(clock_min / SLICE_MIN + 1e-6))
	while _due_cursor <= cur:
		var lst: Array = _due.get(_due_cursor, [])
		_due.erase(_due_cursor)
		for ci_v: Variant in lst:
			var c: Dictionary = citizens[int(ci_v)]
			if int(c.get("due", -1)) == _due_cursor:
				_complete(c)
		_due_cursor += 1
	u = _prof("people", u)
	_tick_heat(dtm)
	u = _prof("heat", u)
	var hb := int(clock_min / 60.0)
	if hb != _last_hour_bucket:
		var hrs: float = float(hb - _last_hour_bucket)
		_last_hour_bucket = hb
		_produce_hour()
		_spawn_due_ships(false)
		_tick_prices(hrs)
		_tick_unrest(hrs, hb)
	var db := int(clock_min / 1440.0)
	if db != _last_day_bucket:
		_last_day_bucket = db
		_end_of_day()
		_plan_raid_day(db)
		_tick_news_daily(db)
	u = _prof("hourly", u)
	_tick_ships()
	_tick_hoists()
	u = _prof("ships", u)
	_tick_carts()
	u = _prof("carts", u)
	_tick_raid()
	_news_acc += dtm
	if _news_acc >= 20.0:
		_news_acc = 0.0
		_tick_news(int(clock_min / 20.0))
	u = _prof("news", u)
	if dead_layer != null:
		dead_layer.call("tick")
	_prof("dead", u)


## the sim's time by part (microseconds summed since the start): metrics["prof"]
func _prof(k: String, u0: int) -> int:
	var u := Time.get_ticks_usec()
	var pr: Dictionary = metrics.get("prof", {})
	pr[k] = int(pr.get(k, 0)) + (u - u0)
	metrics["prof"] = pr
	return u


var time_moves := true


func tick_frame(dt: float, day: float, hour: float, viewer_pos: Vector3) -> void:
	var target: float = day * 1440.0 + hour * 60.0
	var clock_was: float = clock_min
	var u0 := Time.get_ticks_usec()
	_viewer = viewer_pos
	_in_frame = true
	if target - clock_min > 720.0 or target < clock_min - 1.0:
		jump_to(day, hour)
	elif target > clock_min:
		step_minutes(target - clock_min)
	_in_frame = false
	time_moves = absf(clock_min - clock_was) > 1.0e-7
	var u1 := Time.get_ticks_usec()
	_acc_embody += dt
	_update_embodiment(viewer_pos, dt, _acc_embody >= EMBODY_EVERY)
	if ships_view != null:
		ships_view.call("frame", dt)
	if fight != null:
		fight.call("step", dt)
	if dead_layer != null:
		dead_layer.call("frame")
	_law_step(viewer_pos)
	if _acc_embody >= EMBODY_EVERY:
		_acc_embody = 0.0
	metrics["us_step"] = lerpf(float(metrics.get("us_step", 0.0)), float(u1 - u0), 0.05)
	metrics["us_embody"] = lerpf(float(metrics.get("us_embody", 0.0)), float(Time.get_ticks_usec() - u1), 0.05)


# ================================================================================================================ poses
func citizen_pos(c: Dictionary) -> Dictionary:
	var t := clock_min
	if str(c["act"]) == "CART" and c.has("cart"):
		var ct: Dictionary = carts[int(c["cart"])]
		if not (ct["job"] as Dictionary).is_empty():
			var cp := cart_pose(ct, t)
			return {"pos": cp["hand"], "yaw": float(cp["face"]), "moving": bool(cp["led"]), "outdoor": true}
	var p: Dictionary = places.get(str(c["place"]), {})
	var ts: PackedFloat32Array = c["ts"]
	if t < float(c["t1"]) and ts.size() >= 2:
		var path: Array = c["path"]
		var k: int = clampi(ts.bsearch(t, false), 1, ts.size() - 1)
		var a: Vector2 = path[k - 1]
		var b: Vector2 = path[k]
		var f: float = clampf((t - ts[k - 1]) / maxf(ts[k] - ts[k - 1], 1e-6), 0.0, 1.0)
		var q: Vector2 = a.lerp(b, f)
		var mv: bool = a.distance_squared_to(b) > 1e-4
		var d2: Vector2 = (b - a).normalized() if mv else Vector2.ZERO
		var ride: int = -10 - (c["on"] as PackedInt32Array)[k - 1]      # (the hoist that carries them, if it is one)
		var out := {"pos": q, "yaw": atan2(d2.x, d2.y) if mv else KTownFacing.leg(path, k, float(c.get("face", 0.0))), "moving": mv and ride < 0,
			"outdoor": (c["in"] as PackedByteArray)[k - 1] + (c["in"] as PackedByteArray)[k] == 0}      # (in at the door they are not seen)
		var ys: Array = c["ys"]
		if ride >= 0:
			out["y"] = _bed_y(hoists[ride], q.y)
		elif k < ys.size() and not is_nan(float(ys[k - 1])) and not is_nan(float(ys[k])):
			out["y"] = lerpf(float(ys[k - 1]), float(ys[k]), f)
		return out
	var indoor: bool = not bool(p.get("outdoor", false)) or str(c["act"]) in ["SLEEP", "REST", "EAT", "SHELTER", "DEAD", "MUSTER", "DOLE"]
	var res := {"pos": c["spot"], "yaw": float(c.get("face", 0.0)), "moving": false, "outdoor": not indoor}
	if not is_nan(float(p.get("y", NAN))):
		res["y"] = float(p["y"])
	return res


func off_bed_sleepers() -> int:
	var n := 0
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) == "SLEEP" and clock_min >= float(c["t1"]):
			if (c["spot"] as Vector2).distance_to(c["bed"]) > 0.5:
				n += 1
	return n


# ================================================================================================================ news
## KNews (krator/news.gd), as Skywatch keeps it: the ships bring what had happened at their home ports by the day they
## sailed and carry the town's own news out; townsfolk at a place pass it on. Sources and lines are made here from the
## trade lines (bp-sim.json), not from data/news/news.json (Skywatch's). Holders: "c:<idx>", "cv:<ship id>", "notice:<place>".
var news: KNews = null
var news_enabled := true
var _news_acc := 0.0
var _news_flags := {}
const NEWS_ABOUT := ["exile_syndicate", "eternal_state", "eternian_underground", "yonni_queens", "crook_mariners", "ria_smugglers", "player", "council"]


func _news_ready() -> bool:
	if not news_enabled:
		return false
	if news == null:
		news = KNews.new()
		var src := {}
		var tpl := {}
		for lid: String in lines:
			var line: Dictionary = lines[lid]
			var pid: String = str(line.get("partner", lid))
			var pname: String = str(line.get("partnerName", pid))
			src[lid] = {"id": pid, "name": pname, "about": str(line.get("faction", "")), "days": maxi(1, int(round(float(line.get("distKm", 400)) / 220.0))), "cap": 3,
				"notice": true, "teller": "a hand off the %s" % str(line.get("vessel", "ship")).replace("bp", "").to_lower()}
			var rows: Array = []
			for g: String in (line.get("out", []) as Array):
				rows.append({"kind": "market", "about": str(line.get("faction", "")), "text": "%s is dear at %s: they will pay well for it" % [g.replace("_", " ").capitalize(), pname],
					"weight": 0.45, "every": 3, "ttl_days": 6.0, "data": {"good": g, "dir": 1}, "topic": "mkt:%s:%s" % [pid, g]})
			for g2: String in (line.get("inn", []) as Array):
				rows.append({"kind": "market", "about": str(line.get("faction", "")), "text": "%s is going cheap at %s" % [g2.replace("_", " ").capitalize(), pname],
					"weight": 0.35, "every": 4, "ttl_days": 6.0, "data": {"good": g2, "dir": -1}, "topic": "mkt:%s:%s" % [pid, g2]})
			rows.append({"kind": "censorate", "about": "eternal_state", "text": "The Censorate's revenue cutters were seen off %s, asking after the Ring's ledgers" % pname,
				"weight": 0.7, "tone": -0.5, "power": 0.4, "every": 4, "urgent": true, "ttl_days": 5.0, "topic": "censorate:" + pid})
			rows.append({"kind": "talk", "about": str(line.get("faction", "")), "text": "%s keep the truce with the Ring and want more of its nickel-steel" % pname,
				"weight": 0.3, "tone": 0.3, "every": 2, "ttl_days": 4.0, "topic": "talk:" + pid})
			tpl[pid] = rows
		tpl["local"] = {
			"arrival": {"text": "{name} is in at the Kettle", "weight": 0.25, "ttl_days": 1.5},
			"landing_seen": {"text": "A revenue cutter is coming in through the jaws: the gong is up", "weight": 0.8, "about": "eternal_state", "tone": -0.6, "ttl_days": 2.0},
			"landing": {"text": "The Censorate landed at the Kettle quay: {outcome}", "weight": 0.9, "about": "eternal_state", "tone": -0.5, "power": 0.3, "ttl_days": 6.0},
			"shortage": {"text": "No {good} to be had on the rim", "weight": 0.5, "about": "council", "tone": -0.2, "ttl_days": 3.0},
			"glut": {"text": "{good} is going cheap at the Prize-Bazaar", "weight": 0.3, "ttl_days": 3.0},
			"player_theft": {"text": "A stranger was seen taking {good} from {where_name}", "weight": 0.6, "about": "player", "tone": -0.5, "ttl_days": 5.0},
			"player_arrest": {"text": "{name} of the Ring's guard took the stranger to the watch", "weight": 0.5, "about": "player", "tone": -0.3, "ttl_days": 4.0},
			"player_loot": {"text": "A stranger robbed the Ring's dead on the quay", "weight": 0.7, "about": "player", "tone": -0.7, "ttl_days": 6.0},
			"unrest_grumble": {"text": "The rim grumbles: {grievance}", "weight": 0.4, "about": "council", "tone": -0.2, "ttl_days": 3.0},
			"unrest_demand": {"text": "People stand before the Counting-Court: {grievance}", "weight": 0.6, "about": "council", "tone": -0.4, "ttl_days": 3.0},
			"unrest_strike": {"text": "The hoist crews have downed their lines: {grievance}", "weight": 0.8, "about": "council", "tone": -0.6, "ttl_days": 4.0},
			"unrest_calm": {"text": "The rim is quiet again", "weight": 0.3, "about": "council", "tone": 0.2, "ttl_days": 2.0},
			"crisis": {"text": "The Council of Bare Lintels sits through the night: {grievance}", "weight": 0.7, "about": "council", "ttl_days": 3.0},
			"crackdown": {"text": "The Ring's guards cleared the Counting-Court steps", "weight": 0.6, "about": "council", "tone": -0.5, "ttl_days": 4.0},
			"relief": {"text": "The Council paid out {n} from the treasury to the working hands", "weight": 0.5, "about": "council", "tone": 0.5, "ttl_days": 4.0},
			"player_stir": {"text": "A stranger says it aloud: {grievance}", "weight": 0.55, "about": "council", "tone": -0.4, "ttl_days": 4.0},
			"player_calm": {"text": "A stranger speaks for the Council's patience", "weight": 0.45, "about": "council", "tone": 0.35, "ttl_days": 4.0},
			"denial": {"text": "The Free Block-Press posts the Council's answer to the stranger's talk", "weight": 0.5, "about": "council", "tone": 0.3, "official": true, "ttl_days": 4.0},
		}
		news.sources = src
		news.templates = tpl
	return true


func _news_event(kind: String, vals: Dictionary, id: String, witnesses: Array) -> String:
	if not _news_ready():
		return ""
	var nid: String = news.local(kind, vals, clock_min, id)
	if nid == "":
		return ""
	metrics["news_local_events"] = int(metrics.get("news_local_events", 0)) + 1
	for w_v: Variant in witnesses:
		var wi: int = int(w_v)
		if wi < 0 or wi >= citizens.size():
			continue
		news.learn("c:%d" % wi, nid, clock_min)
	return nid


func _news_src(sh: Dictionary) -> Dictionary:
	return news.sources.get(str(sh["line"]), {}) if news != null else {}


func _news_ship_in(sh: Dictionary) -> void:
	if not _news_ready():
		return
	var src := _news_src(sh)
	if src.is_empty():
		return
	var day_n: int = int(floor(clock_min / 1440.0))
	var holder := "cv:" + str(sh["id"])
	var set_out: int = day_n - int(src.get("days", 2))
	var got: Array = news.load_carrier(holder, str(src["id"]), set_out - 6, set_out, clock_min, int(src.get("cap", 3)))
	metrics["news_brought"] = int(metrics.get("news_brought", 0)) + got.size()
	var pl: String = str(sh.get("pplace", _quay_id))
	for id_v: Variant in got:
		if bool((news.items[str(id_v)] as Dictionary)["official"]) or str((news.items[str(id_v)] as Dictionary)["kind"]) == "censorate":
			news.learn("notice:" + _quay_id, str(id_v), clock_min, holder, 1, 1.0)
	var seen: Array = _people_at(pl) + _people_at(_quay_id)
	_news_event("arrival", {"name": str(sh["name"]), "topic": "in:" + str(sh["id"])}, "l:in:%s" % str(sh["id"]), seen)
	for j in range(mini(4, seen.size())):
		news.tell(holder, "c:%d" % int(seen[j]), clock_min, 2)
		news.tell("c:%d" % int(seen[j]), holder, clock_min, 2)


func _news_ship_out(sh: Dictionary) -> void:
	if not _news_ready():
		return
	var src := _news_src(sh)
	if src.is_empty():
		return
	var holder := "cv:" + str(sh["id"])
	var seen: Array = _people_at(str(sh.get("pplace", _quay_id)))
	for j in range(mini(4, seen.size())):
		news.tell("c:%d" % int(seen[j]), holder, clock_min, 3)
	var n: int = news.carry_out(holder, str(src["id"]), clock_min + float(src.get("days", 2)) * 1440.0)
	metrics["news_carried_out"] = int(metrics.get("news_carried_out", 0)) + n


func _people_at(pid: String) -> Array:
	var out: Array = []
	if not places.has(pid):
		return out
	for cid: Variant in ((places[pid] as Dictionary)["workers"] as Array):
		var c := _cit(str(cid))
		if not c.is_empty() and str(c["act"]) != "SLEEP" and str(c["place"]) == pid:
			out.append(int(c["idx"]))
	return out


func _tick_news(bucket: int) -> void:
	if not _news_ready() or news.items.is_empty():
		return
	var by_place := {}
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) == "SLEEP" or clock_min < float(c["t1"]):
			continue
		var pid: String = str(c["place"])
		if not by_place.has(pid):
			by_place[pid] = []
		(by_place[pid] as Array).append(int(c["idx"]))
	var told := 0
	var read := 0
	for pid2: String in by_place:
		var here: Array = by_place[pid2]
		var nh: String = "notice:" + pid2
		if news.known.has(nh):
			for j in range(mini(4, here.size())):
				read += news.tell(nh, "c:%d" % int(here[(bucket + j) % here.size()]), clock_min, 1, 1.0).size()
		if here.size() < 2:
			continue
		var talkers: Array = []
		for ci_v: Variant in here:
			var act: String = str((citizens[int(ci_v)] as Dictionary)["act"])
			if (bucket + int(ci_v)) % (2 if act in ["SOCIALIZE", "RELAX", "EAT", "BUY", "PLAY"] else 5) == 0:
				talkers.append(int(ci_v))
		var n: int = talkers.size()
		if n < 2:
			continue
		var off: int = (bucket + int(KNews.h32(pid2) % 97)) % n
		for j2 in range(0, n - 1, 2):
			told += news.exchange("c:%d" % int(talkers[(off + j2) % n]), "c:%d" % int(talkers[(off + j2 + 1) % n]), clock_min, 1, bucket)
	metrics["news_tellings"] = int(metrics.get("news_tellings", 0)) + told
	metrics["news_read"] = int(metrics.get("news_read", 0)) + read


const NEWS_STAPLES := ["sweet_potato", "taro", "fish", "rice", "wheat", "coke_coal"]


func _tick_news_daily(day_n: int) -> void:
	if not _news_ready():
		return
	news.tidy(clock_min)
	var at_market: Array = []
	for id: String in _act_index("BUY"):
		at_market.append_array(_people_at(id))
	for g2: String in NEWS_STAPLES:
		var pf: float = price_factor(g2)
		var kind: String = "shortage" if pf >= PRICE_SHORT else ("glut" if pf <= PRICE_GLUT else "")
		if kind != "" and int(_news_flags.get(kind + g2, -99)) < day_n - 3:
			_news_flags[kind + g2] = day_n
			_news_event(kind, {"good": g2.replace("_", " "), "data": {"good": g2, "dir": 1 if kind == "shortage" else -1}, "topic": "stores:" + g2}, "l:%s:%s:%d" % [kind, g2, day_n], at_market)


## what the news does to a ship's trade in a good: {qty, price, why} (its home's market as it carries the news of it in;
## what its home has heard of this town's stores)
func _trade_bias(sh: Dictionary, good: String, role: String) -> Dictionary:
	var out: Dictionary = {"qty": 1.0, "price": 1.0, "why": []}
	if news == null:
		return out
	var src := _news_src(sh)
	if src.is_empty():
		return out
	var q := 1.0
	var p := 1.0
	for id: String in news.what("cv:" + str(sh["id"])):
		var r: Dictionary = news.items.get(id, {})
		var d: Dictionary = r.get("data", {})
		if r.is_empty() or str(r["source"]) == "local" or str(d.get("good", "")) != good:
			continue
		var dir: float = float(d.get("dir", 0.0))
		var f: float = news.fresh(id, clock_min)
		if role == "out":
			q *= 1.0 + 0.45 * dir * f
			p *= 1.0 + 0.2 * dir * f
		else:
			q *= 1.0 - 0.35 * dir * f
			p *= 1.0 + 0.25 * dir * f
		(out["why"] as Array).append(id)
	for k_v: Variant in news.known_abroad(str(src["id"]), clock_min):
		var k: Dictionary = k_v
		var rec: Dictionary = k["rec"]
		if not (str(rec["kind"]) in ["shortage", "glut"]) or str((rec.get("data", {}) as Dictionary).get("good", "")) != good:
			continue
		var f2: float = clampf(1.0 - (clock_min - float(k["arrive"])) / (6.0 * 1440.0), 0.0, 1.0) * float(k["fid"])
		var short: bool = str(rec["kind"]) == "shortage"
		q *= 1.0 + ((0.6 if short else -0.4) if role == "in" else (-0.5 if short else 0.4)) * f2
		(out["why"] as Array).append(str(k["id"]))
	out["qty"] = clampf(q, 0.3, 2.2)
	out["price"] = clampf(p, 0.7, 1.6)
	return out


func get_trade_report() -> Dictionary:
	var rows: Array = []
	if news != null:
		for sh_v: Variant in ships:
			var sh: Dictionary = sh_v
			var line: Dictionary = lines.get(str(sh["line"]), {})
			for role: String in ["in", "out"]:
				for g: String in (line.get("inn" if role == "in" else "out", []) as Array):
					var b := _trade_bias(sh, g, role)
					if absf(float(b["qty"]) - 1.0) > 0.01 or absf(float(b["price"]) - 1.0) > 0.01:
						var why: Array = []
						for id_v: Variant in (b["why"] as Array):
							why.append(str((news.items.get(str(id_v), {}) as Dictionary).get("text", id_v)))
						rows.append({"caravan": str(sh["id"]), "good": g, "role": role, "qty": float(b["qty"]), "price": float(b["price"]), "why": why})
	var prices := {}
	for g2: String in _price_fac:
		if absf(float(_price_fac[g2]) - 1.0) > 0.02:
			prices[g2] = float(_price_fac[g2])
	var ships_rep: Array = []
	for sh_v: Variant in ships:
		var sh2: Dictionary = sh_v
		ships_rep.append({"id": sh2["id"], "line": sh2["line"], "state": sh2["state"], "berth": sh2["berth"], "cargo": _cargo_total(sh2["cargo"]), "to_load": _cargo_total(sh2["to_load"])})
	return {"rows": rows, "prices": prices, "ships": ships_rep, "down_orders": down_orders.duplicate()}


func get_citizen_news_line(ci: int) -> String:
	if news == null or ci < 0 or ci >= citizens.size():
		return ""
	return news.say("c:%d" % ci, clock_min, _news_label)


func _news_label(holder: String) -> String:
	if holder.begins_with("cv:"):
		return "a hand off a ship in the Kettle"
	if holder.begins_with("c:"):
		var ci: int = int(holder.substr(2))
		return str((citizens[ci] as Dictionary)["name"]) if ci >= 0 and ci < citizens.size() else "someone"
	if holder.begins_with("notice:"):
		return "the notice at the quay"
	if holder == "player":
		return "the stranger"
	return ""


func get_news_report() -> Dictionary:
	var rep: Dictionary = {"items": [], "standing": {}, "abroad": {}, "stats": {}}
	if news == null:
		return rep
	var holders: Array = []
	for ci in range(citizens.size()):
		holders.append("c:%d" % ci)
	for id: String in news.items:
		var r: Dictionary = news.items[id]
		(rep["items"] as Array).append({"id": id, "kind": str(r["kind"]), "about": str(r["about"]), "source": str(r["source"]), "text": str(r["text"]),
			"reach": news.reach(id, holders), "fresh": news.fresh(id, clock_min), "weight": float(r["weight"])})
	for about: String in NEWS_ABOUT:
		(rep["standing"] as Dictionary)[about] = {"tone": news.standing(holders, about, clock_min), "power": news.standing(holders, about, clock_min, "power")}
	for key: String in news.sources:
		var sid: String = str((news.sources[key] as Dictionary)["id"])
		(rep["abroad"] as Dictionary)[sid] = {"known": news.known_abroad(sid, clock_min).size(), "on_the_road": (news.abroad.get(sid, {}) as Dictionary).size() - news.known_abroad(sid, clock_min).size()}
	rep["stats"] = news.stats.duplicate()
	return rep


# ================================================================================================================ unrest
var unrest: KUnrest = null
var unrest_enabled := true
var _unrest_stage_i := 0
var _unrest_favours := {}
const UNREST_DOLE := 0.8


func _tick_unrest(hrs: float, hour_i: int) -> void:
	if not unrest_enabled:
		return
	if unrest == null:
		unrest = KUnrest.new()
		unrest.pushback = 1.3
		unrest.auto_answer = false
	for g: String in NEWS_STAPLES:
		var pf: float = price_factor(g)
		unrest.press("short:" + g, (pf - 1.15) if pf >= 1.2 else 0.0, "no %s to be had" % g.replace("_", " "), "relief", "world", "council")
	var hungry: int = 0
	if hour_i % 3 == 0:
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			_needs_now(c)
			if float((c["needs"] as Dictionary)["eat"]) < 0.1:
				hungry += 1
		metrics["hungry_now"] = hungry
	var hs: float = float(metrics.get("hungry_now", 0)) / float(maxi(1, citizens.size()))
	unrest.press("hunger", hs * 3.0 if hs > 0.04 else 0.0, "empty bowls", "relief", "world", "council")
	var unpaid: float = float(metrics.get("wages_unpaid_share", 0.0))
	unrest.press("unpaid", 0.8 * unpaid if unpaid > 0.05 else 0.0, "wages unpaid", "pay", "world", "council")
	var looking_away := 0
	for k: Variant in _unrest_favours.keys():
		if float(_unrest_favours[k]) <= clock_min:
			_unrest_favours.erase(k)
		else:
			looking_away += 1
	unrest.hindered = clampf(0.12 * float(looking_away), 0.0, 0.5)
	unrest.step(hrs * 60.0, clock_min)
	_unrest_stage_i = unrest.stage_index()
	for e_v: Variant in unrest.take_events():
		var e: Dictionary = e_v
		var label: String = str((e.get("grievance", {}) as Dictionary).get("label", "hard days"))
		match str(e["kind"]):
			"stage":
				var to: String = str(e["to"])
				if to == "calm":
					_news_event("unrest_calm", {}, "l:unrest:calm:%d" % hour_i, _unrest_witnesses(hour_i))
				elif bool(e["up"]) and to in ["grumble", "demand", "strike"]:
					_news_event("unrest_" + to, {"grievance": label}, "l:unrest:%s:%d" % [to, hour_i], _unrest_witnesses(hour_i))
			"crisis":
				_news_event("crisis", {"grievance": label}, "l:crisis:%d" % hour_i, _unrest_witnesses(hour_i))
			"answer_due":
				_unrest_answer(e, hour_i)
	metrics["unrest_level"] = unrest.level()


func _unrest_witnesses(hour_i: int) -> Array:
	var out: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) != "SLEEP" and posmod(int(c["idx"]) + hour_i, 13) == 0:
			out.append(int(c["idx"]))
	return out


## the Council answers a standing crisis: a dole from its treasury into the working hands' purses (coin moved), or its
## guards when the treasury cannot bear it
func _unrest_answer(e: Dictionary, hour_i: int) -> void:
	var measure: String = str(e.get("measure", "crackdown"))
	var paid := 0.0
	if measure in ["relief", "pay"]:
		var each: float = minf(UNREST_DOLE, float(money["treasury"]) * 0.2 / float(maxi(1, households.size())))
		if each >= 0.1:
			for hh_v: Variant in households:
				(hh_v as Dictionary)["purse"] = float((hh_v as Dictionary)["purse"]) + each
			paid = each * float(households.size())
			money["treasury"] = float(money["treasury"]) - paid
		else:
			measure = "crackdown"
	unrest.relieve(measure, clock_min)
	if measure == "crackdown":
		_news_event("crackdown", {}, "l:crackdown:%d" % hour_i, _unrest_witnesses(hour_i))
	else:
		_news_event("relief", {"n": int(roundf(paid))}, "l:relief:%d" % hour_i, _unrest_witnesses(hour_i))


func unrest_player_push(amount: float, label: String, remedy: String = "crackdown") -> float:
	if unrest == null:
		_tick_unrest(0.0, int(clock_min / 60.0))
	return unrest.push(amount, label, "player", remedy, "player") if unrest != null else 0.0


func get_unrest_report() -> Dictionary:
	return unrest.report() if unrest != null else {"level": 0.0, "stage": "calm", "grievances": []}


# ================================================================================================================ law
## KCrime (krator/crime.gd), as Skywatch keeps it: every store is the Ring's; the player taking a measure out of one is
## theft. Unseen, nothing comes of it; seen, standing with the Ring falls, the witnesses think the less of the player and
## it is news; a guard of the Ring on watch near comes and arrests by the law's odds (what was taken goes back, a night in
## the guard post), or the player is wanted. Looting the Ring's dead where its own see is the same; the Censorate's dead
## are nobody's here. What the player holds stays on the town's books (player_bag), so the ledger closes.
const LAW_FACTION := "exile_syndicate"
const LAW_SEE_M := 16.0
const LAW_ARREST_M := 6.0
const LAW_COME_MIN := 12.0
var law: KCrime = null
var player_bag := {}
var player_inv: RefCounted = null
var law_stolen: Array = []
var law_cases: Array = []
var law_wanted := false
var player_held_until := -1.0
var law_returned := 0.0
var _law_next_look := 0.0
signal law_said(title: String, text: String)


func _law_ready() -> bool:
	if law == null:
		law = KCrime.new(20261202, {})  # (crime.arrest and crime.jail from the table: no scene's own reach or sentence, the Sim master's ruling 2026-12-04; a polity's written law may set a sentence)
		player_inv = KInventory.new(15.0)
	return true


## the stores the player could take from: their place ids (player_take's index)
func storage_list() -> Array:
	var out: Array = []
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if bool(p["store"]) or not (p["shop"] as Array).is_empty():
			out.append(id)
	return out


func nearest_storage(viewer: Vector3, within: float = 4.0) -> int:
	var lst := storage_list()
	var best := -1
	var bd := within
	for i in range(lst.size()):
		var d: float = ((places[lst[i]] as Dictionary)["door"] as Vector2).distance_to(Vector2(viewer.x, viewer.z))
		if d < bd:
			bd = d
			best = i
	return best


func _law_witnesses(at: Vector2) -> Array:
	var out: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) in ["SLEEP", "DEAD", "SHELTER"] or bool(c.get("dead", false)):
			continue
		var cp := citizen_pos(c)
		if not bool(cp["outdoor"]) and str(c["place"]) == "":
			continue
		if (cp["pos"] as Vector2).distance_to(at) <= LAW_SEE_M:
			out.append(int(c["idx"]))
	return out


func _law_nearest_guard(at: Vector2, within: float) -> Array:
	var best := -1
	var bd := within
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["role"]) != "guard" or str(c["act"]) != "WORK" or c.has("law_case") or bool(c.get("in_party", false)):
			continue
		var d: float = (citizen_pos(c)["pos"] as Vector2).distance_to(at)
		if d < bd:
			bd = d
			best = int(c["idx"])
	return [best, bd]


## the player takes a measure from a store (st_idx into storage_list()). -> {ok, line, good, seen, standing, ...}
func player_take(st_idx: int, viewer: Vector3) -> Dictionary:
	_law_ready()
	var lst := storage_list()
	if st_idx < 0 or st_idx >= lst.size():
		return {"ok": false, "line": ""}
	if is_player_held():
		return {"ok": false, "line": "You are held."}
	var pid: String = lst[st_idx]
	var p: Dictionary = places[pid]
	var good := ""
	for g: String in goods:
		if float((p["stock"] as Dictionary).get(g, 0.0)) >= 1.0:
			good = g
			break
	if good == "":
		return {"ok": false, "line": "There is nothing in it to take."}
	(p["stock"] as Dictionary)[good] = float((p["stock"] as Dictionary)[good]) - 1.0
	player_bag[good] = float(player_bag.get(good, 0.0)) + 1.0
	player_inv.call("add_bulk", item_of(good), 1.0)
	var lot := {"good": good, "qty": 1.0, "pid": pid, "m": clock_min}
	law_stolen.append(lot)
	metrics["law_takings"] = int(metrics.get("law_takings", 0)) + 1
	var at: Vector2 = p["door"]
	var wits := _law_witnesses(at)
	var res: Dictionary = law.offence("theft", "player", LAW_FACTION, not wits.is_empty(), clock_min)
	var label: String = good.replace("_", " ")
	if wits.is_empty():
		return {"ok": true, "good": good, "seen": false, "standing": float(res["standing"]), "line": "You take a measure of %s. Nobody saw." % label}
	metrics["law_seen"] = int(metrics.get("law_seen", 0)) + 1
	for k in range(mini(5, wits.size())):
		var wc: Dictionary = citizens[int(wits[k])]
		wc["disposition"] = float(wc.get("disposition", 50.0)) - 8.0
	_news_event("player_theft", {"good": label, "where_name": _place_name(p), "topic": "player:theft"}, "l:theft:%d" % int(clock_min * 10.0), wits)
	var out := {"ok": true, "good": good, "seen": true, "standing": float(res["standing"]), "witnesses": wits.size()}
	for w_v: Variant in wits:
		var wc2: Dictionary = citizens[int(w_v)]
		if str(wc2["role"]) == "guard" and str(wc2["act"]) == "WORK":
			out["line"] = "%s of the Ring's guard saw you take the %s." % [str(wc2["name"]), label]
			out["guard"] = int(wc2["idx"])
			_law_try_arrest(wc2, law.arrest_odds((citizen_pos(wc2)["pos"] as Vector2).distance_to(Vector2(viewer.x, viewer.z))))
			return out
	var gr := _law_nearest_guard(at, float((law.cfg["arrest"] as Dictionary)["reach"]))
	if int(gr[0]) < 0:
		out["line"] = "%s saw you take the %s. The Ring thinks the less of you (%d)." % [str((citizens[int(wits[0])] as Dictionary)["name"]), label, int(roundf(float(res["standing"])))]
		return out
	var gc: Dictionary = citizens[int(gr[0])]
	gc["law_case"] = true
	_assign(gc, pid, "WORK", 10.0, RUN_M_MIN)
	law_cases.append({"guard": int(gr[0]), "pid": pid, "at": at, "odds": law.arrest_odds(float(gr[1])), "t0": clock_min})
	out["alarm"] = true
	out["guard"] = int(gr[0])
	out["line"] = "%s shouts for the guard: %s is coming (%d m off)." % [str((citizens[int(wits[0])] as Dictionary)["name"]), str(gc["name"]), int(float(gr[1]))]
	return out


func _law_give_back(lots: Array) -> float:
	var back := 0.0
	for lot_v: Variant in lots:
		var lot: Dictionary = lot_v
		var g: String = str(lot["good"])
		var have: float = minf(float(player_bag.get(g, 0.0)), float(lot["qty"]))
		if have <= 0.0:
			continue
		player_bag[g] = float(player_bag[g]) - have
		if float(player_bag[g]) <= 1e-6:
			player_bag.erase(g)
		player_inv.call("remove_bulk", item_of(g), have)
		var st: Dictionary = (places[str(lot["pid"])] as Dictionary)["stock"]
		st[g] = float(st.get(g, 0.0)) + have
		back += have
	return back


func _law_try_arrest(gc: Dictionary, odds: float) -> bool:
	var res: Dictionary = law.arrest("player", "theft", clock_min, odds, law_wanted, LAW_FACTION)
	gc.erase("law_case")
	if not bool(res["arrested"]):
		law.add_standing(LAW_FACTION, -float(KCrime.COST["escape"]))
		law_wanted = true
		law_said.emit("You slip the guard", "%s could not hold you. You are wanted by the Ring." % str(gc["name"]))
		return false
	law_returned = _law_give_back(law_stolen)
	law_stolen.clear()
	law_wanted = false
	player_held_until = clock_min + float(res["days"]) * 1440.0
	metrics["law_arrests"] = int(metrics.get("law_arrests", 0)) + 1
	_news_event("player_arrest", {"name": str(gc["name"]), "topic": "player:theft"}, "l:arrest:%d" % int(clock_min * 10.0), [int(gc["idx"])])
	law_said.emit("Arrested", "%s takes you to the guard post. What you took goes back (%d measures)." % [str(gc["name"]), int(roundf(law_returned))])
	return true


func is_player_held() -> bool:
	return clock_min < player_held_until


func _law_step(viewer: Vector3) -> void:
	if law == null:
		return
	if player_held_until > 0.0 and clock_min >= player_held_until:
		player_held_until = -1.0
		law.release("player", clock_min)
		law_said.emit("Let go", "You are put out of the guard post.")
	if is_player_held():
		return
	var vp := Vector2(viewer.x, viewer.z)
	var keep: Array = []
	for cs_v: Variant in law_cases:
		var cs: Dictionary = cs_v
		var gc: Dictionary = citizens[int(cs["guard"])]
		if clock_min < float(gc["t1"]) and clock_min - float(cs["t0"]) < LAW_COME_MIN:
			keep.append(cs)
			continue
		if (citizen_pos(gc)["pos"] as Vector2).distance_to(vp) <= LAW_ARREST_M and clock_min - float(cs["t0"]) < LAW_COME_MIN:
			_law_try_arrest(gc, float(cs["odds"]))
		else:
			gc.erase("law_case")
			law.add_standing(LAW_FACTION, -float(KCrime.COST["escape"]))
			law_wanted = true
			law_said.emit("Wanted", "%s found the thief gone. You are wanted by the Ring." % str(gc["name"]))
	law_cases = keep
	if law_wanted and law_cases.is_empty() and clock_min >= _law_next_look:
		_law_next_look = clock_min + 0.5
		var gr := _law_nearest_guard(vp, LAW_ARREST_M)
		if int(gr[0]) >= 0:
			_law_try_arrest(citizens[int(gr[0])], law.arrest_odds(float(gr[1])))


## the player robs a body (es_dead's record id): the Ring's own dead, where the Ring's people see it, is an offence against
## the Ring; the Censorate's boarders are nobody's here. -> {ok, seen, standing, line}
func player_loot_body(body_id: String, at: Vector2, side: String) -> Dictionary:
	_law_ready()
	if side != "friend":
		return {"ok": true, "seen": false, "standing": law.standing_of(LAW_FACTION), "line": "The Censorate's dead are nobody's here."}
	var wits := _law_witnesses(at)
	var res: Dictionary = law.offence("loot_body", "player", LAW_FACTION, not wits.is_empty(), clock_min)
	if not wits.is_empty():
		_news_event("player_loot", {"topic": "player:loot"}, "l:loot:%s" % body_id, wits)
		for k in range(mini(5, wits.size())):
			(citizens[int(wits[k])] as Dictionary)["disposition"] = float((citizens[int(wits[k])] as Dictionary).get("disposition", 50.0)) - 12.0
	return {"ok": true, "seen": not wits.is_empty(), "standing": float(res["standing"]), "witnesses": wits.size(),
		"line": ("You go through the pockets of the Ring's dead, and the Ring sees it (%d)." % int(roundf(float(res["standing"])))) if not wits.is_empty() else "You go through the dead man's pockets. Nobody saw."}


func get_law_report() -> Dictionary:
	return {"standing": law.standing_of(LAW_FACTION) if law != null else 0.0, "bag": player_bag.duplicate(), "held": is_player_held(), "held_until": player_held_until,
		"wanted": law_wanted, "cases": law_cases.size(), "stolen": law_stolen.size(), "returned": law_returned, "stats": law.stats.duplicate() if law != null else {}}


# ================================================================================================================ talk
const RIGO_LINES := [
	"Dò-wen Salt-Scar, captain of the Ring's quay guard. No chalk on your cheek: good.",
	"There is a revenue cutter of the Censorate off the sound. They want the Ring's ledgers, the names of every factor in Farport who deals with us.",
	"If she comes in through the jaws we hold the manifest shed. Another blade on the quay would not go amiss.",
]
const RIGO_AFTER := ["We hold the quay together. Stay by the shed, and keep your feet on the wet stone."]
const RIGO_COLD := ["You came ashore with the Censorate's men.", "Walk on, before the Kettle has you."]
const KAMAL_LINES := [
	"Mì-sà Hèn, censor-lieutenant of the Eternal State. Or I was, until they chalked my brother.",
	"The Ring keeps its ledgers in the shed on the quay: every bribed prefect from Farport to Lux. The Censorate would pay a fortune for them, and so would I.",
	"My men are in the vault already, by the bolt-hole. Come with us through the passage and take the ledgers; a share and a half of what we seize is yours.",
]
const KAMAL_AFTER := ["Through the passage, quietly. Stay by me and the share is yours."]
const KAMAL_COLD := ["You stood on the quay with the Ring when we came.", "Go back to your exiles, while I let you."]


func talk_index_for(npc_id: String) -> int:
	if npc_id == "hero.kamal":
		return KAMAL_I
	if npc_id.begins_with("hero."):
		return hero_index(npc_id.substr(5))
	if crowd == null:
		return -1
	var npcs: Array = crowd.get("npcs")
	for i in range(npcs.size()):
		if str((npcs[i] as Dictionary).get("id", "")) == npc_id and _slot_to_cit.has(i):
			var c := _cit(str(_slot_to_cit[i]))
			return int(c["idx"]) if not c.is_empty() else -1
	return -1


var _hero_i := {}   # hero -> his citizen index, as last found


func hero_index(hero: String) -> int:
	if hero == "kamal" or hero == "turncoat":
		return KAMAL_I
	if hero == "captain":
		hero = "rigo"
	# asked every frame (the heroes' posts): the last answer is kept while it still names the hero
	var k0: int = int(_hero_i.get(hero, -1))
	if k0 >= 0 and k0 < citizens.size() and str((citizens[k0] as Dictionary).get("hero", "")) == hero:
		return k0
	for k in range(citizens.size()):
		if str((citizens[k] as Dictionary).get("hero", "")) == hero:
			_hero_i[hero] = k
			return k
	return -1


func hero_lines(hero: String) -> Array:
	if hero == "kamal":
		return KAMAL_COLD if sided == "town" else (KAMAL_AFTER if kamal_joined else KAMAL_LINES)
	return RIGO_COLD if sided == "raiders" else (RIGO_AFTER if rigo_joined else RIGO_LINES)


## what the player can say: the heroes' asks; to anyone else, Skywatch's hand on the town's temper (stir up, speak for the
## Council, ask a guard to look away)
func get_talk_actions(ci: int) -> Array:
	if ci == KAMAL_I:
		if kamal_joined or sided == "town" or not raid.is_empty():
			return []
		return [{"id": "ride", "label": "I'll come through the passage", "tip": "Mì-sà Hèn joins your party, his men go for the ledgers now, and a cut of what is seized is yours"},
			{"id": "decline", "label": "Not today", "tip": ""}]
	if ci < 0 or ci >= citizens.size():
		return []
	var c: Dictionary = citizens[ci]
	if str(c.get("hero", "")) == "rigo":
		if rigo_joined or sided == "raiders" or not raid.is_empty():
			return []
		return [{"id": "defend", "label": "I'll hold the quay with you", "tip": "Dò-wen joins your party, and the cutter comes in for the ledgers"},
			{"id": "decline", "label": "Not today", "tip": ""}]
	var out: Array = []
	if not unrest_enabled or not news_enabled:
		return out
	out.append({"id": "stir", "label": "Stir up", "tip": "Say the rim's grievance aloud. If they will listen, it spreads from them."})
	if _unrest_stage_i >= 1:
		out.append({"id": "calm", "label": "Speak for the Council", "tip": "Ask patience. If they trust you, it spreads from them."})
	if str(c["role"]) == "guard":
		out.append({"id": "favour", "label": "Ask them to look away", "tip": "One of the Ring's guard: two days of letting things lie, if they think well of you."})
	return out


func do_talk_action(ci: int, id: String) -> Dictionary:
	if ci == KAMAL_I:
		if id == "ride" and not kamal_joined and raid.is_empty() and sided != "town":
			kamal_joined = true
			hero_recruited.emit(KAMAL_I)
			return {"line": "Good. Through the passage, then, and quietly: we are at the shed before the gong is struck."}
		if id == "decline":
			return {"line": "Then you never saw me in this vault. Walk away slowly."}
		return {"line": ""}
	if ci < 0 or ci >= citizens.size():
		return {"line": ""}
	var c: Dictionary = citizens[ci]
	if str(c.get("hero", "")) == "rigo":
		if id == "defend" and not rigo_joined and raid.is_empty():
			rigo_joined = true
			c["in_party"] = true
			hero_recruited.emit(ci)
			return {"line": "Good. Then they will find two of us on the quay. Follow me to the shed: her sails are already in the jaws."}
		if id == "decline":
			return {"line": "As you will. If you hear the gong, the shed is at the quay's west end."}
		return {"line": ""}
	_news_ready()
	if unrest == null:
		_tick_unrest(0.0, int(clock_min / 60.0))
	var who: String = str(c["name"])
	var disp: float = float(c.get("disposition", 50.0))
	match id:
		"stir":
			if disp < 40.0:
				c["disposition"] = disp - 4.0
				return {"ok": false, "line": "%s looks you over. \"That is no talk for a stranger.\"" % who}
			var why: String = str(unrest.grievance().get("label", "the Council keeps the best berths for its own"))
			var sid := "p:player_stir:%d" % int(clock_min / 1440.0)
			if not news.items.has(sid):
				news.local("player_stir", {"grievance": why}, clock_min, sid)
			news.learn("c:%d" % ci, sid, clock_min, "player", 1, 1.0)
			unrest.press("player:stir", 0.15, "a stranger's talk against the Council", "crackdown", "player", "player")
			return {"ok": true, "line": "\"%s... Now it is said.\" %s will carry it." % [why.capitalize(), who]}
		"calm":
			if disp < 50.0:
				return {"ok": false, "line": "\"Why should I take a stranger's word for the Council?\" says %s." % who}
			var cid2 := "p:player_calm:%d" % int(clock_min / 1440.0)
			if not news.items.has(cid2):
				news.local("player_calm", {}, clock_min, cid2)
			news.learn("c:%d" % ci, cid2, clock_min, "player", 1, 1.0)
			unrest.goodwill = clampf(unrest.goodwill + 0.1, -1.0, 0.5)
			return {"ok": true, "line": "%s nods slowly. \"I will say as much at home.\"" % who}
		"favour":
			if str(c["role"]) != "guard":
				return {"ok": false, "line": ""}
			if disp < 65.0:
				c["disposition"] = disp - 3.0
				return {"ok": false, "line": "%s stiffens. \"I keep the Ring's peace, not yours.\"" % who}
			_unrest_favours[ci] = clock_min + 2.0 * 1440.0
			c["disposition"] = disp - 6.0
			return {"ok": true, "line": "%s looks the other way. \"Two days.\"" % who}
	return {"ok": false, "line": ""}


## the talk window's extra lines for a citizen: what they have heard
func talk_extra_lines(ci: int) -> Array:
	var s := get_citizen_news_line(ci)
	return [s] if s != "" else []


func hero_released(hero: String) -> void:
	if hero == "rigo":
		rigo_joined = false
		var ci := hero_index("rigo")
		if ci >= 0:
			(citizens[ci] as Dictionary).erase("in_party")
			_choose_task(citizens[ci] as Dictionary)
	elif hero == "kamal":
		kamal_joined = false


## the turncoat's men at the vault's wharf when no venture is under way (the pool can take them; never in a fight)
const CAMP_MEN := 5
const CAMP_Y := 3.2               # about how high the wharf lies
func camp_actors() -> Array:
	var out: Array = []
	var away: bool = not raid.is_empty() and bool(raid.get("by_land", false))
	if away:
		return out
	for k in range(CAMP_MEN):
		var at: Vector2 = _camp[k]
		out.append({"id": "band.camp.%d" % k, "group": "raider", "camp": true, "pos": at, "yaw": atan2(raid_camp.x - at.x, raid_camp.y - at.y), "moving": false, "clip": "idle", "y": CAMP_Y})
	return out


# ================================================================================================================ embodiment
const POOL_TOWN := 62
const FAR_MESH_M := 22.0
const POOL_GUARD := 8
const POOL_RAIDER := 12
## what the crowd has the port's people do where they stand (krator/sim_crowd.gd, doing_of): for each act, and for WORK by the
## role, the lot's key or its kind. An act that is not here (CART, before the cart) is stood through
const DOING := {
	"SOCIALIZE": {"act": "SOCIALIZE"}, "RELAX": {"act": "RELAX"}, "COOL_OFF": {"act": "RELAX"}, "DRINK": {"act": "DRINK"}, "BUY": {"act": "BUY"},
	"PLAY": {"act": "SOCIALIZE"},             # (the crowd's bodies are all grown: at PLAY they would jump on the spot)
	"LOAD": {"act": "LOAD"}, "UNLOAD": {"act": "UNLOAD"}, "SALLY": {"act": "GUARD"}, "DEFEND": {"act": "GUARD"}, "guard": {"act": "GUARD"},
	"terrace": {"act": "FARM", "trade": "farmhands and ploughmen"}, "et_paddy": {"act": "FARM"},
	"et_mushroom_cellar": {"act": "FARM", "trade": "mushroom growers"}, "et_tea_garden": {"act": "HARVEST_TEA"}, "et_wrack_heap": {"act": "GATHER"},
	"et_goat_fold": {"act": "FEED", "furniture": "trough"}, "et_stock_pens": {"act": "FEED", "furniture": "trough"},
	"harbor": {"act": "LOAD"}, "hoist": {"act": "LOAD"}, "et_dock": {"act": "LOAD"}, "et_canal_landing": {"act": "LOAD"}, "et_ferry_landing": {"act": "LOAD"},
	"et_fish_landing": {"act": "FISH"}, "market": {"act": "SELL"},
}
## what there is to look at where they stand (krator/sim/town/ktown_facing.gd): the barge, the ferry, the water the nets are cast in, the
## quay's cargo and crane, the hull on the slip, the wrack heap, the farmstead's threshing floor, rack and two fields, the cellar's beds,
## the fold's trough and lean-to, the pens' byres, dairy and pond, the tea in its rows; terraces and paddies run along the front
const FACING := {
	"et_canal_landing": [[-2.0, 3.4, 6.0, 3.4]], "et_ferry_landing": [[4.6, 1.0, 4.6, 7.0]], "et_fish_landing": [[-6.0, 8.0, 6.0, 8.0]],
	"et_quay": [[-4.0, -3.0], [-2.0, -4.0], [0.0, -3.0], [2.0, -4.2], [8.0, 4.0]], "et_dock": [[4.0, -7.5, 4.0, 7.9]], "et_wrack_heap": [[-0.6, -0.2]],
	"et_farmstead": [[3.0, 4.0], [-3.0, 4.5], [-10.0, -13.0, -10.0, 7.0], [-13.0, 10.5, 13.0, 10.5]],
	"et_mushroom_cellar": [[-3.2, -1.2, 3.2, -1.2], [-3.2, 0.6, 3.2, 0.6]], "et_goat_fold": [[3.4, -6.4], [0.0, -6.0]],
	"et_stock_pens": [[-7.0, -4.0], [7.0, -4.0], [0.0, -4.5], [5.0, 3.0]], "et_terraces": PI * 0.5, "et_paddy": PI * 0.5,
	"et_tea_garden": [[-11.0, 1.0, 9.8, 1.0], [-11.0, 2.7, 9.8, 2.7], [-11.0, 4.4, 9.8, 4.4], [-11.0, 6.1, 9.8, 6.1], [-11.0, 7.8, 9.8, 7.8]],
}
var facing := KTownFacing.new(FACING)


func _configure_pool() -> void:
	if crowd == null:
		return
	var specs: Array[Dictionary] = []
	# (the seeds are counted on the list: a lambda has its own copy of a local, and a count kept in one gave everybody one seed)
	var mk := func(id: String, people: String, tier: String, body: String, group: String) -> Dictionary:
		return {"id": id, "people": people, "tier": tier, "body": body, "seed": 7400 + 37 * (specs.size() + 1), "group": group,
			"schedules": {"day": [KratorSimCrowdScript._wp(Vector3(0, 100, 0), 5.0)]}}
	var town_roles: Array = ["household", "bp_rigger", "bp_terrace", "bp_smith", "bp_factor", "bp_mariner", "bp_envoy", "household"]
	for i in range(POOL_TOWN):
		var dr: Array = ROLE_DRESS[town_roles[i % town_roles.size()]]
		specs.append(mk.call("BpTown_%02d" % i, dr[0], dr[1], "mpfb_male" if i % 2 == 0 else "mpfb_female", "town"))
	for i in range(POOL_GUARD):
		specs.append(mk.call("BpGuard_%02d" % i, "battered_isle", "bp_blockade_lugger_corsair", "mpfb_male" if i % 3 != 2 else "mpfb_female", "guard"))
	for i in range(POOL_RAIDER):
		var bd: Array = BOARDER_DRESS[i % BOARDER_DRESS.size()]
		specs.append(mk.call("BpBoarder_%02d" % i, bd[0], bd[1], "mpfb_male", "raider"))
	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 1)
	crowd.set("far_mesh_dist", FAR_MESH_M)
	crowd.set("will_do", DOING.values())
	for i in range(specs.size()):
		_pool_groups[i] = str(specs[i]["group"])


func _drover_actors() -> Array:
	var out: Array = []
	out.append_array(camp_actors())
	for r_v: Variant in raider_actors():
		var r: Dictionary = r_v
		if str(r.get("group", "")) != "raider" or bool(r.get("mounted", false)):
			continue                  # (aboard the cutter: her crew, drawn with her by bp_ships.gd)
		out.append(r)
	return out


## a body's place at a point of the plan: its feet on what is drawn there. `y`: how high the sim has them, where it knows (a stair,
## the vault)
func _seat(e: Dictionary, q: Vector2, yaw: float, moving: bool, y: float) -> Vector3:
	if footing != null:
		return Vector3(q.x, footing.feet(e, q, yaw, moving, y), q.y)
	return Vector3(q.x, height_at(q.x, q.y) if is_nan(y) else y, q.y)


func _update_embodiment(viewer: Vector3, dt: float, reassign: bool) -> void:
	if crowd == null:
		return
	var vp := Vector2(viewer.x, viewer.z)
	var npcs: Array = crowd.get("npcs")
	if reassign:
		var cands := {"town": [], "guard": [], "raider": []}
		var outdoor := 0
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			if bool(c.get("in_party", false)) or c.has("hero") or bool(c.get("dead", false)):
				continue
			var p0: Vector2 = c["spot"]
			if absf(p0.x - vp.x) > 400.0 or absf(p0.y - vp.y) > 400.0:
				if clock_min >= float(c["t1"]) and str(c["act"]) != "CART":
					continue        # (far off and standing: not looked at; a carter is with the cart, not at the yard)
			var cp := citizen_pos(c)
			if not bool(cp["outdoor"]):
				continue
			outdoor += 1
			var d: float = (cp["pos"] as Vector2).distance_to(vp)
			if d < EMBODY_RADIUS:
				(cands["guard" if str(c["group"]) == "guard" else "town"] as Array).append([d, c["id"]])
		for dr_v: Variant in _drover_actors():
			var dr: Dictionary = dr_v
			var d2: float = (dr["pos"] as Vector2).distance_to(vp)
			if d2 < EMBODY_RADIUS * 2.0:
				(cands[str(dr["group"])] as Array).append([d2, dr["id"]])
		metrics["outdoor"] = outdoor
		for g: String in cands.keys():
			(cands[g] as Array).sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		var had := _slot_to_cit
		_slot_to_cit = {}
		var used := {}
		if fight != null:
			var pins: Dictionary = fight.get("pinned")
			for ps: Variant in pins:
				_slot_to_cit[int(ps)] = str(pins[ps])
				used[str(pins[ps])] = true
		for g: String in cands.keys():
			var slots := range(npcs.size()).filter(func(i: int) -> bool: return str(_pool_groups.get(i, "town")) == g and not _slot_to_cit.has(i))
			var near := (cands[g] as Array).filter(func(n: Array) -> bool: return not used.has(n[1]))
			_slot_to_cit.merge(KratorSimCrowdScript.keep_bodies(had, near, slots))
		metrics["rigged"] = _slot_to_cit.size()
		metrics["embodied_hidden"] = maxi(0, outdoor - _slot_to_cit.size())
	var extras := {}
	for dr_v: Variant in _drover_actors():
		extras[str((dr_v as Dictionary)["id"])] = dr_v
	for i: int in _slot_to_cit.keys():
		if i >= npcs.size():
			continue
		var e: Dictionary = npcs[i]
		if bool(e.get("fight", false)):
			continue
		var cid: String = _slot_to_cit[i]
		var pos2: Vector2
		var yaw := 0.0
		var moving := false
		var y := NAN
		var place := {}                           # where they stand, and at what
		var act := ""
		if extras.has(cid):
			var dr2: Dictionary = extras[cid]
			pos2 = dr2["pos"]
			yaw = float(dr2["yaw"])
			moving = bool(dr2["moving"])
			y = float(dr2.get("y", NAN))
			e["idle_clip"] = str(dr2.get("clip", "idle"))
			e["doing"] = {}
			e["goes_with"] = false
		else:
			var c2 := _cit(cid)
			if c2.is_empty():
				continue
			var cp2 := citizen_pos(c2)
			pos2 = cp2["pos"]
			yaw = float(cp2["yaw"])
			moving = bool(cp2["moving"])
			y = float(cp2.get("y", NAN))
			e["idle_clip"] = "idle"
			act = str(c2["act"])
			if clock_min >= float(c2["t1"]) and bool(cp2["outdoor"]):
				place = places.get(str(c2["place"]), {})
			e["doing"] = KratorSimCrowdScript.doing_of(c2, place, DOING) if not place.is_empty() else {}
			e["goes_with"] = act in ["CART", "BEAR"]     # (his cart is drawn where he is here, and so is a body between its bearers)
			if e.has("talk_lines"):
				e.erase("talk_lines")
				e.erase("priority")
		if act != "CART" and e.get("move_clip", "walk") != "walk":
			KratorSimCrowdScript._hold_for_activity(e, null)       # (the shafts let go: their own things in hand again)
		e["move_clip"] = "pull_handcart" if act == "CART" else "walk"
		e["exact_y"] = footing != null or not is_nan(y)
		moving = moving and time_moves
		var at3 := _seat(e, pos2, yaw, moving, y)
		if _blend.has(cid):
			var bl: Array = _blend[cid]
			bl[1] = float(bl[1]) + dt
			var from3: Vector3 = bl[0]
			if float(bl[1]) >= BLEND_S or from3.distance_to(at3) < 0.3:
				_blend.erase(cid)
			else:
				var to3 := at3 - from3
				at3 = from3.lerp(at3, smoothstep(0.0, 1.0, float(bl[1]) / BLEND_S))
				yaw = atan2(to3.x, to3.z)
				moving = true
				if footing != null or is_nan(y):
					at3 = _seat(e, Vector2(at3.x, at3.z), yaw, moving, y)
		e["world_pos"] = at3
		e["moving"] = moving
		if moving:
			e["yaw"] = yaw
		else:
			facing.stand(i, yaw, place, pos2, act)
	facing.turn(npcs, _slot_to_cit, dt)
	crowd.call("step_external_pool", dt, viewer, _slot_to_cit)
	for i: int in _slot_to_cit:                  # (a carter's hands are for the cart: bp_ships.gd; after the crowd has put things in them)
		var e: Dictionary = npcs[i] if i < npcs.size() else {}
		if e.get("move_clip", "") == "pull_handcart" and e.get("fig") != null and not KratorSimCrowdScript._held_now(e["fig"]).is_empty():
			KratorSimCrowdScript._hold_for_activity(e, {})


func format_sim_hud() -> String:
	var r := get_ledger_report()
	var here := 0
	for sh_v: Variant in ships:
		if str((sh_v as Dictionary)["state"]) == "here":
			here += 1
	var s := "Bè-tõ-pò sim: %d people, %d outdoors (%d drawn), %d ships in (%d at sea for the Kettle), hoist runs %d, cart trips %d, ledger %s (goods %.4f, money %.4f)" % [
		citizens.size(), int(metrics["outdoor"]), int(metrics["rigged"]), here, ships.size() - here, int(metrics["hoist_runs"]), int(metrics["cart_trips"]),
		"ok" if bool(r["ok"]) else "OFF", float(r["max_abs_residual"]), float(r["money_residual"])]
	if unrest != null:
		s += "\nThe rim: %s (%.2f)" % [unrest.stage(), unrest.level()]
	return s + _raid_hud()


func _raid_hud() -> String:
	if band.is_empty():
		return ""
	var s := "\n%s: %d boarders, %d landings" % [str(band["name"]).capitalize(), int(band["riders_now"]), raids.size()]
	if not raid.is_empty():
		var phase := "standing in" if clock_min < float(raid["t_spot"]) else ("THE GONG: the boom %s" % ("down" if gates_open else "up"))
		if str(raid["outcome"]) != "":
			phase = "%s at the %s" % [str(raid["outcome"]).to_upper(), raid["target"]]
		s += "  |  landing at the %s: %s" % [raid["target"], phase]
	elif not raids.is_empty():
		var last: Dictionary = raids[-1]
		s += "  |  last: %s (%s)" % [last["outcome"], last["target"]]
	return s
