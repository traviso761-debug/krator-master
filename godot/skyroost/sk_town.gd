extends Node3D
## Skyroost's townsfolk: forty Wingclaw (Bįtł'aa) Beast Riders. Thirty live in the Great Tree's platform huts and the
## rookery; the ten farmers live in the farm village's stilt houses, by their fields. Each has a deterministic `riders`
## name (KSimNames), a household, a bed, a trade with two work spots, and a day: sleep, a meal, work, a midday meal,
## work, the evening meal, company. The tree's people eat at the hearth on the second deck; the farmers eat and keep
## company on their threshing floor and take the midday meal in the field (sim-integration section 3: far workers do
## not walk home at noon). They walk a graph of the tree (ramps, decks, bridges, the lift) and of the farm (ladders,
## the floor, the fields), embodied as KCharFigure figures through KratorSimCrowd's external pool.
##
##   var t := SkTown.new(); t.clock_x = <game s a world s>; t.setup(layout, ground, tree, sites); add_child(t)
##   t.step(dt, hour, cam_pos)        # each frame; hour 0..24
##
## Walks take their real time at KGamePace's town pace, so a day is planned round them: each person leaves for a meal
## or for bed early enough to be there when it starts (the walk's game time at `clock_x`), and starts work or company
## when the walk ends. The day is Town Lite (ASSET-PACK-PLANS.md 1.3): a home, a job at a place, places that fill needs,
## a schedule.

const SkLayout := preload("res://skyroost/sk_layout.gd")
const SkTree := preload("res://skyroost/sk_tree.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KGP := preload("res://krator/game_pace.gd")
const KCharGround := preload("res://krator/character/kchar_ground.gd")

const CHILD_MPS := 1.8
const LIFT_MPS := 2.5
## How far the farmers sit from the threshing floor's centre (the granary stands on it, 3 m round).
const FLOOR_SEAT_R := 9.0
## A walk to the midday meal longer than this (game hours) and the meal is taken at work instead.
const LUNCH_WALK_H := 0.25
## A person's second work spot is their own only within this walk of the first (metres); else one spot, two clips.
const PAIR_NEAR_M := 60.0
## How far apart two of the farmers are who talk in the evening on their threshing floor (metres).
const COMPANY_M := 1.4
## Kg drawn from a bounded food store (godot/krator/CARGO.md) for each meal served; no store stock -> no drawn food.
const MEAL_KG := 0.45
## Minimum shoulder-to-shoulder spacing kept between walkers moving on the same level (metres).
const WALK_SEP_M := 0.78

## Roles: count, trade key, clips and props at the two work spots, where they work, the crowd tier.
const ROLES := [
	{"role": "roost keeper", "n": 6, "where": "rookery", "clips": ["sweep", "ual_water"], "props": [{}, {"R": "bucket"}], "tier": "lancer"},
	{"role": "rigger", "n": 6, "where": "decks", "clips": ["ual_repair", "hammer_anvil"], "props": [{"R": "hammer"}, {"R": "hammer"}], "tier": "trade"},
	{"role": "cook", "n": 3, "where": "hearth", "clips": ["ual_pickup_table", "craft_bench"], "props": [{}, {}], "tier": "peasant"},
	{"role": "farmer", "n": 10, "where": "farm", "clips": ["ual_plant", "ual_water"], "props": [{"R": "hoe"}, {"R": "bucket"}], "tier": "peasant"},
	{"role": "weaver", "n": 5, "where": "platforms", "clips": ["craft_bench", "ual_repair"], "props": [{}, {}], "tier": "trade"},
	{"role": "child", "n": 6, "where": "play", "clips": ["laugh_stand", "pick_up"], "props": [{}, {}], "tier": "peasant"},
	{"role": "elder", "n": 4, "where": "council", "clips": ["sit_floor_talk", "ual_talk"], "props": [{}, {}], "tier": "noble"},
]
## How they sit to a meal, on the boards or on the ground: by the seat, so that nobody sits just as the one beside them does. Out at the work
## place there is no one to talk to. (There is no bench here: the crowd sets them down on it, KratorSimCrowd._put_on.)
const MEAL_SITS := ["sit_floor", "sit_floor_drink", "sit_floor_talk"]
const PACKED_SITS := ["sit_floor", "sit_floor_drink"]

var layout: SkLayout
var ground: RefCounted
var tree: RefCounted
var sites: RefCounted
var astar := AStar3D.new()
var node_pos: Array[Vector3] = []
var node_kind: Array[String] = []      # "walk", "ground", "lift"
var people: Array = []                 # see _make_people
var crowd: Node = null
var _person := {}                      # id -> the person: whose a crowd's entry is
var hearth := Vector3.ZERO
var _bound := {}
var _last_hour := -1.0
## The clock: game seconds a world second (KGamePace's 1x: a day in DAY_REAL_MIN). Set before the town enters the tree;
## set_clock() re-plans everyone's day for another speed.
var clock_x := 1440.0 / KGP.DAY_REAL_MIN
## Leave early for meals and bed (the tests turn it off to show the day falls apart without it).
var lead := true
var _diners := 0               # the tree's people, who eat at the hearth
var _lunch_diners := 0         # those of them who come to the hearth at noon (packed into facing pairs/trio)
var _grown := 0                # the grown ones of them, who keep company on the council deck
var _farmers: Array = []       # those of the farm, a couple one after the other
var _tree_reach := 0.0         # how far the tree's walks reach from its trunk (the platforms on their limbs)
var _farm_homes: Array = []    # {node, beds, used, at}: the stilt houses the farmers sleep in
var _obstacles: Array = []     # [Vector2 centre, radius]: houses and the granary, which ground walks go round
## Real bounded food stores (godot/krator/CARGO.md): "hearth" (deck 1 larder + grain bin) and "granary" (farm floor bin).
var stores := {}
var meals_served := 0
var food_consumed_kg := 0.0
var _last_harvest_day := -1
var _sim_day := 0
var _store_root: Node3D = null


func setup(l: SkLayout, g: RefCounted, t: RefCounted, s: RefCounted) -> void:
	layout = l
	ground = g
	tree = t
	sites = s


func _ready() -> void:
	_build_graph()
	_build_hearth()
	_build_stores()
	_make_people()
	_spawn_crowd()
	_build_lights()


var lights: Array = []     # {light, acts, y}: the hearth fire and the council deck's lanterns


## Warm lights that only burn when someone is awake by them after dark (2600 K): the hearth fire while people eat or sit
## round it on its deck, the council deck's lanterns while people keep company there. Nobody there, or asleep: dark.
## Each light counts only the people on its own deck (the farmers eat at the same hours, on their floor).
func _build_lights() -> void:
	var fire := OmniLight3D.new()
	fire.name = "HearthFire"
	fire.light_color = Color(1.0, 0.62, 0.32)
	fire.light_energy = 2.4
	fire.omni_range = 11.0
	fire.shadow_enabled = false
	fire.position = hearth + Vector3(0, 0.7, 0)
	add_child(fire)
	lights.append({"light": fire, "acts": ["eat", "company"], "y": hearth.y})
	var base: Vector3 = tree.get("base")
	var d: Dictionary = (tree.get("decks") as Array)[2]
	for k in 6:
		var a := TAU * float(k) / 6.0 + 0.3
		var lamp := OmniLight3D.new()
		lamp.name = "CouncilLantern%d" % k
		lamp.light_color = Color(1.0, 0.68, 0.38)
		lamp.light_energy = 1.3
		lamp.omni_range = 7.0
		lamp.position = Vector3(base.x + cos(a) * (float(d["r_out"]) - 0.4), float(d["y"]) + 1.6, base.z + sin(a) * (float(d["r_out"]) - 0.4))
		add_child(lamp)
		lights.append({"light": lamp, "acts": ["company"], "y": float(d["y"])})


## Lights on where people are awake at their place after dark (sun below 6 degrees).
func sync_lights(sun_alt_rad: float) -> void:
	var dark := sun_alt_rad < 0.1
	for l: Dictionary in lights:
		var on := false
		if dark:
			var acts: Array = l["acts"]
			var ly: float = l["y"]
			for p: Dictionary in people:
				if not bool(p["moving"]) and String(p["act"]) in acts and absf((p["pos"] as Vector3).y - ly) < 1.5:
					on = true
					break
		(l["light"] as Light3D).visible = on


## The hearth on the second deck: a stone-lined fire tray (on a clay slab: it is a wooden deck), logs, a tripod.
func _build_hearth() -> void:
	var SB: GDScript = load("res://skyroost/sk_build.gd")
	var MyMesh: GDScript = load("res://mycelia/my_mesh.gd")
	var stone: Dictionary = MyMesh.call("buf")
	var wood: Dictionary = MyMesh.call("buf")
	SB.call("box", stone, Transform3D(Basis(), hearth + Vector3(0, 0.06, 0)), Vector3(1.8, 0.12, 1.8), MyMesh.call("lin", "#8a7a6a"))
	for k in 10:
		var a := TAU * float(k) / 10.0
		SB.call("box", stone, Transform3D(Basis(Vector3.UP, a), hearth + Vector3(cos(a) * 0.75, 0.2, sin(a) * 0.75)),
				Vector3(0.3, 0.22, 0.42), MyMesh.call("lin", "#6e665e"))
	for k in 4:
		var a := TAU * float(k) / 4.0 + 0.4
		SB.call("beam", wood, hearth + Vector3(cos(a) * 0.45, 0.18, sin(a) * 0.45), hearth + Vector3(-cos(a) * 0.1, 0.42, -sin(a) * 0.1),
				0.12, 0.12, MyMesh.call("lin", "#4a3a2a"))
		if k < 3:
			SB.call("beam", wood, hearth + Vector3(cos(a) * 0.9, 0.0, sin(a) * 0.9), hearth + Vector3(0, 1.9, 0), 0.06, 0.06,
					MyMesh.call("lin", "#6a5640"))
	var mi := MeshInstance3D.new()
	mi.name = "Hearth"
	mi.mesh = MyMesh.call("build", [[stone, MyMesh.call("body", "rock.granite.tor", 0.9)], [wood, MyMesh.call("body", "wood.log.carved", 0.88)]])
	add_child(mi)


## Real bounded food stores (godot/krator/CARGO.md): drawn containers with capacities from BASE_CONTAINER_SPECS
## (`min(cap_kg, cap_m3 * kg_m3)`) and full-size cargo synced via KratorItemCatalog. Meals draw MEAL_KG from their store;
## an empty store draws no food in the containers and puts no food in diners' hands.
func _build_stores() -> void:
	var cat := KratorItemCatalog.shared()
	_store_root = Node3D.new()
	_store_root.name = "FoodStores"
	add_child(_store_root)
	var base0: Vector3 = tree.get("base")
	var d1: Dictionary = (tree.get("decks") as Array)[1]
	var mid1 := (float(d1["r_in"]) + float(d1["r_out"])) * 0.5 + 0.4
	var ha := atan2(hearth.z - base0.z, hearth.x - base0.x)
	# Hearth Larder containers placed right beside the hearth on Deck 1 (clear of struts and diners)
	var spots := _deck_seats([[ha - 0.14, mid1 - 1.15], [ha - 0.14, mid1 + 0.95], [ha - 0.08, mid1 + 0.25]], hearth.y)
	var hearth_bin_pos: Vector3 = spots[0]
	var hearth_chest_pos: Vector3 = spots[1]
	var hearth_cargo_pos: Vector3 = spots[2]
	var h_yaw := _yaw_to(hearth_bin_pos, hearth)
	var bin_spec: Dictionary = cat.container_specs.get("grain_bin", {"cap_kg": 480.0, "cap_m3": 0.64})
	var chest_spec: Dictionary = cat.container_specs.get("larder_chest", {"cap_kg": 220.0, "cap_m3": 0.30})
	var grain_dens: float = float(cat.good_density("grain"))
	var meat_dens: float = float(cat.good_density("meat"))
	var bin_cap: float = minf(float(bin_spec.get("cap_kg", 480.0)), float(bin_spec.get("cap_m3", 0.64)) * grain_dens)
	var chest_cap: float = minf(float(chest_spec.get("cap_kg", 220.0)), float(chest_spec.get("cap_m3", 0.30)) * meat_dens)
	var h_bed := {"bed": Vector2(0.95, 0.72), "height": 0.68}
	var h_bed_cap: float = cat.cargo_bed_kg("grain", h_bed["bed"] as Vector2, 1, float(h_bed["height"]))
	var h_grain_cap: float = minf(bin_cap, maxf(h_bed_cap, 120.0))

	var h_node := Node3D.new()
	h_node.name = "HearthLarder"
	_store_root.add_child(h_node)
	var c_bin := cat.instantiate_storage_container("grain_bin", {}, false, 1, "beast_riders")
	c_bin.position = hearth_bin_pos
	c_bin.rotation.y = h_yaw
	h_node.add_child(c_bin)
	var c_chest := cat.instantiate_storage_container("larder_chest", {}, false, 1, "beast_riders")
	c_chest.position = hearth_chest_pos
	c_chest.rotation.y = _yaw_to(hearth_chest_pos, hearth)
	h_node.add_child(c_chest)
	var h_mount := Node3D.new()
	h_mount.name = "HearthFoodCargo"
	h_mount.position = hearth_cargo_pos
	h_mount.rotation.y = _yaw_to(hearth_cargo_pos, hearth)
	h_node.add_child(h_mount)
	var h_init_grain: float = minf(h_grain_cap, 96.0)
	var h_init_meat: float = minf(chest_cap, 48.0)
	var h_cargo := cat.instantiate_cargo("grain", minf(h_init_grain, h_bed_cap), "beast_riders", h_bed)
	h_mount.add_child(h_cargo)
	stores["hearth"] = {
		"id": "hearth", "pos": hearth_cargo_pos, "good": "grain",
		"cap_kg": h_grain_cap + chest_cap, "bed_cap_kg": h_bed_cap,
		"stock": {"grain": h_init_grain, "meat": h_init_meat},
		"caps": {"grain": h_grain_cap, "meat": chest_cap},
		"cargo_node": h_cargo, "bed": h_bed, "overflow_kg": 0.0,
	}

	# Farm Granary Store on the threshing floor
	var fl: Vector3 = sites.get("farm_floor")
	var g_pos := fl + Vector3(4.2, 0.0, 2.4)
	g_pos.y = float(ground.call("height_at", g_pos.x, g_pos.z))
	var g_node := Node3D.new()
	g_node.name = "FarmGranaryStore"
	_store_root.add_child(g_node)
	var g_bin := cat.instantiate_storage_container("grain_bin", {}, false, 1, "beast_riders")
	g_bin.position = g_pos
	g_node.add_child(g_bin)
	var g_mount := Node3D.new()
	g_mount.name = "GranaryFoodCargo"
	g_mount.position = g_pos + Vector3(1.25, 0.0, 0.0)
	g_mount.position.y = float(ground.call("height_at", g_mount.position.x, g_mount.position.z))
	g_node.add_child(g_mount)
	var g_bed := {"bed": Vector2(1.05, 0.80), "height": 0.72}
	var g_bed_cap: float = cat.cargo_bed_kg("grain", g_bed["bed"] as Vector2, 1, float(g_bed["height"]))
	var g_init: float = minf(bin_cap, 96.0)
	var g_cargo := cat.instantiate_cargo("grain", minf(g_init, g_bed_cap), "beast_riders", g_bed)
	g_mount.add_child(g_cargo)
	stores["granary"] = {
		"id": "granary", "pos": g_pos, "good": "grain",
		"cap_kg": bin_cap, "bed_cap_kg": g_bed_cap,
		"stock": {"grain": g_init},
		"caps": {"grain": bin_cap},
		"cargo_node": g_cargo, "bed": g_bed, "overflow_kg": 0.0,
	}


func store_stock_kg(store_id: String) -> float:
	if not stores.has(store_id):
		return 0.0
	var st: Dictionary = (stores[store_id] as Dictionary)["stock"]
	var total := 0.0
	for k: String in st:
		total += float(st[k])
	return total


func store_cap_kg(store_id: String) -> float:
	if not stores.has(store_id):
		return 0.0
	return float((stores[store_id] as Dictionary)["cap_kg"])


func store_overflow_kg(store_id: String) -> float:
	if not stores.has(store_id):
		return 0.0
	var s: Dictionary = stores[store_id]
	var cn: Node = s.get("cargo_node") as Node
	var node_ov: float = float(cn.get_meta("cargo_overflow_kg", 0.0)) if cn != null else 0.0
	return maxf(float(s.get("overflow_kg", 0.0)), node_ov)


func set_store_stock(store_id: String, grain_kg: float, meat_kg: float = 0.0) -> void:
	if not stores.has(store_id):
		return
	var s: Dictionary = stores[store_id]
	var caps: Dictionary = s["caps"]
	var st: Dictionary = s["stock"]
	st["grain"] = clampf(grain_kg, 0.0, float(caps.get("grain", 0.0)))
	if caps.has("meat"):
		st["meat"] = clampf(meat_kg, 0.0, float(caps["meat"]))
	_sync_store_cargo(store_id)


func take_food(store_id: String, kg: float) -> float:
	if not stores.has(store_id) or kg <= 0.0:
		return 0.0
	var st: Dictionary = (stores[store_id] as Dictionary)["stock"]
	var rem := kg
	var taken := 0.0
	for g_key: String in ["grain", "meat"]:
		if rem <= 1e-6 or not st.has(g_key):
			continue
		var avail: float = float(st[g_key])
		var cut: float = minf(avail, rem)
		if cut > 0.0:
			st[g_key] = avail - cut
			taken += cut
			rem -= cut
	if taken > 0.0:
		food_consumed_kg += taken
		_sync_store_cargo(store_id)
	return taken


func add_food(store_id: String, good: String, kg: float) -> float:
	if not stores.has(store_id) or kg <= 0.0:
		return 0.0
	var s: Dictionary = stores[store_id]
	var caps: Dictionary = s["caps"]
	var st: Dictionary = s["stock"]
	if not caps.has(good):
		return 0.0
	var cur: float = float(st.get(good, 0.0))
	var cap: float = float(caps[good])
	var put: float = minf(kg, maxf(0.0, cap - cur))
	if put > 0.0:
		st[good] = cur + put
		_sync_store_cargo(store_id)
	return put


func _sync_store_cargo(store_id: String) -> void:
	if not stores.has(store_id):
		return
	var s: Dictionary = stores[store_id]
	var cn: Node3D = s.get("cargo_node") as Node3D
	if cn == null:
		return
	var shown_kg: float = minf(store_stock_kg(store_id), float(s["bed_cap_kg"]))
	KratorItemCatalog.shared().sync_cargo(cn, shown_kg)
	cn.visible = shown_kg > 0.01


func _meal_store_for(p: Dictionary) -> String:
	return "granary" if bool(p["farm"]) else "hearth"


func _meal_prop(p: Dictionary, clip: String) -> Dictionary:
	if store_stock_kg(_meal_store_for(p)) < MEAL_KG - 1e-4:
		return {}
	if clip == "sit_floor_drink":
		return {"R": "scyvoi_kumis_horn_flask", "L": "bread"}
	return {"R": "bowl", "L": "bread"}


# ------------------------------------------------------------------------------------------------------------------
# The walk graph

func _add_node(p: Vector3, kind := "walk") -> int:
	var id := node_pos.size()
	node_pos.append(p)
	node_kind.append(kind)
	astar.add_point(id, p)
	return id


func _link(a: int, b: int) -> void:
	if a != b and not astar.are_points_connected(a, b):
		astar.connect_points(a, b)


func _nearest(p: Vector3, among: Array) -> int:
	var best := -1
	var bd := INF
	for i: int in among:
		var d := node_pos[i].distance_to(p)
		if d < bd:
			bd = d
			best = i
	return best


var _deck_rings: Array = []     # per deck: Array of node ids round it
var _plat_nodes: Array = []     # per platform: its centre node id
var rookery_node := -1
var ground_node := -1
var lift_nodes: Array = []      # per lift stop (ground, decks, rookery)


func _build_graph() -> void:
	var base: Vector3 = tree.get("base")
	var decks: Array = tree.get("decks")
	var ramps: Array = tree.get("ramps")
	# deck rings: 16 nodes a deck, midway across the planks
	for d: Dictionary in decks:
		var ring: Array = []
		var r := (float(d["r_in"]) + float(d["r_out"])) * 0.5 + 0.8
		for k in 16:
			var a := TAU * float(k) / 16.0
			ring.append(_add_node(Vector3(base.x + cos(a) * r, float(d["y"]), base.z + sin(a) * r)))
		for k in 16:
			_link(ring[k], ring[(k + 1) % 16])
		_deck_rings.append(ring)
	# ramps: every other point; the first turn starts on the ground, each turn ends at its deck
	var prev_end := -1
	for k in ramps.size():
		var pts: Array = ramps[k]
		var last := -1
		var first := -1
		for i in range(0, pts.size(), 2):
			var id := _add_node(pts[i])
			if last >= 0:
				_link(last, id)
			if first < 0:
				first = id
			last = id
		var end_id := _add_node(pts[pts.size() - 1])
		_link(last, end_id)
		_link(end_id, _nearest(node_pos[end_id], _deck_rings[k]))
		if k == 0:
			ground_node = first
			node_kind[first] = "ground"
		else:
			_link(first, _nearest(node_pos[first], _deck_rings[k - 1]))
		prev_end = end_id
	# platforms and bridges
	for p: Dictionary in tree.get("platforms"):
		_plat_nodes.append(_add_node(p["ctr"] as Vector3))
	for b: Dictionary in tree.get("bridges"):
		var walk: Array = b.get("walk", [])
		if walk.is_empty():
			continue
		var ids: Array = []
		for i in range(0, walk.size(), 3):
			ids.append(_add_node(walk[i]))
		ids.append(_add_node(walk[walk.size() - 1]))
		for i in ids.size() - 1:
			_link(ids[i], ids[i + 1])
		for end_i: int in [ids[0], ids[ids.size() - 1]]:
			var e := node_pos[end_i]
			var near_ids: Array = []
			for ring: Array in _deck_rings:
				near_ids.append_array(ring)
			near_ids.append_array(_plat_nodes)
			_link(end_i, _nearest(e, near_ids))
	# the lift: a node at each stop on the tower's inner face, joined up the tower; each joins its deck's ring
	var la: float = SkTree.LIFT_A
	var lr: float = SkTree.LIFT_R
	var o := Vector3(cos(la), 0, sin(la))
	var stops: Array = tree.get("lift_stops")
	for si in stops.size():
		var p := Vector3(base.x, float(stops[si]), base.z) + o * (lr - 0.2)
		var id := _add_node(p, "lift")
		if si > 0:
			_link(lift_nodes[si - 1], id)
		lift_nodes.append(id)
		if si == 0:
			_link(id, ground_node)
		elif si <= decks.size():
			_link(id, _nearest(p, _deck_rings[si - 1]))
	# the rookery: a ring of its own, joined to the top lift stop
	var rk: Dictionary = tree.get("rookery")
	var rring: Array = []
	for k in 12:
		var a := TAU * float(k) / 12.0
		rring.append(_add_node(Vector3(base.x + cos(a) * 12.0, float(rk["y"]), base.z + sin(a) * 12.0)))
	for k in 12:
		_link(rring[k], rring[(k + 1) % 12])
	_link(lift_nodes[lift_nodes.size() - 1], _nearest(node_pos[lift_nodes[lift_nodes.size() - 1]], rring))
	rookery_node = rring[0]
	_deck_rings.append(rring)     # the rookery is the last "deck" for the work-spot pickers
	# the lift costs more than its height in walking, so the low tiers walk the ramp
	for i in node_pos.size():
		if node_kind[i] == "lift":
			astar.set_point_weight_scale(i, 3.0)
	# the hearth on the second deck, at 135 degrees: clear of the ramp's arrival (90), the lift (180) and its leaving (270)
	hearth = node_pos[(_deck_rings[1] as Array)[6]]
	for q: Vector3 in node_pos:
		_tree_reach = maxf(_tree_reach, Vector2(q.x - base.x, q.z - base.z).length())
	_tree_reach += 8.0


## A ground node at p (on the drawn ground), linked straight to the ramp's foot and to every other ground spot within
## 220 m (so a farmer moving between two fields walks between them), where the straight line is clear: it crosses no
## river and passes no house or granary (a walk on the ground follows the drawn surface between two ground nodes, and
## nothing else keeps it out of the water or the walls).
func _ground_spot(p: Vector3) -> int:
	var q := Vector3(p.x, ground.call("height_at", p.x, p.z), p.z)
	var id := _add_node(q, "ground")
	for j in node_pos.size() - 1:
		if node_kind[j] != "ground":
			continue
		if (j == ground_node or node_pos[j].distance_to(q) < 220.0) and _clear_line(node_pos[j], q):
			_link(id, j)
	return id


func _clear_line(a: Vector3, b: Vector3) -> bool:
	var a2 := Vector2(a.x, a.z)
	var b2 := Vector2(b.x, b.z)
	for o: Array in _obstacles:
		var c: Vector2 = o[0]
		if Geometry2D.get_closest_point_to_segment(c, a2, b2).distance_to(c) < float(o[1]):
			return false
	# the river: one look from the middle settles most lines (every point is within half the length of it)
	var seg := a2.distance_to(b2)
	var mid := (a2 + b2) * 0.5
	var clear_r := SkLayout.RIVER_HALF_W + 2.0
	if float(layout.river_near(mid.x, mid.y)["d"]) > seg * 0.5 + clear_r:
		return true
	var n := maxi(2, int(seg / 4.0))
	for k in n + 1:
		var c := a2.lerp(b2, float(k) / float(n))
		if float(layout.river_near(c.x, c.y)["d"]) < clear_r:
			return false
	return true


## The farm village's walk graph: every house and the granary as obstacles for ground walks; in every other stilt house
## a home for a farming couple (a node on the deck, the ladder's top on the deck's rim, its foot on the ground, two
## beds at the back of the hut).
func _build_farm() -> void:
	var farm_huts: Array = []
	for h: Dictionary in sites.get("huts"):
		var at: Vector3 = h["at"]
		_obstacles.append([Vector2(at.x, at.z), float(h["r"]) + 0.6])
		if String(h["site"]) == "farm" and h.has("ladder_top"):
			farm_huts.append(h)
	var fl: Vector3 = sites.get("farm_floor")
	_obstacles.append([Vector2(fl.x, fl.z), 3.6])
	for fi in range(0, farm_huts.size(), 2):
		var h: Dictionary = farm_huts[fi]
		var dc: Vector3 = h["at"]
		var door: float = h["door"]
		var deck := _add_node(dc)
		var top := _add_node(h["ladder_top"] as Vector3)
		var foot := _ground_spot(h["ladder_foot"] as Vector3)
		_link(deck, top)
		_link(top, foot)
		var beds: Array = []
		for s: float in [-1.0, 1.0]:
			var a := door + PI + s * 0.55
			beds.append(dc + Vector3(cos(a) * 1.6, 0.05, sin(a) * 1.6))
		_farm_homes.append({"node": deck, "beds": beds, "used": 0, "at": dc})


# ------------------------------------------------------------------------------------------------------------------
# The people

func _make_people() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7707
	var platforms: Array = tree.get("platforms")
	var rk: Dictionary = tree.get("rookery")
	var base: Vector3 = tree.get("base")
	# homes: each platform hut sleeps three (beds round its wall); the rookery shelter sleeps the rest
	var homes: Array = []
	for pi in platforms.size():
		var c: Vector3 = (platforms[pi] as Dictionary)["ctr"]
		var beds: Array = []
		for b in 3:
			var a := TAU * (float(b) + 0.25) / 3.0 + float(pi)
			beds.append(c + Vector3(cos(a) * 1.7, 0.05, sin(a) * 1.7))
		homes.append({"node": _plat_nodes[pi], "beds": beds, "used": 0})
	var rbeds: Array = []
	for b in 8:
		var a := TAU * float(b) / 8.0 + 0.2
		rbeds.append(Vector3(base.x + cos(a) * 5.2, float(rk["y"]) + 0.05, base.z + sin(a) * 5.2))
	homes.append({"node": rookery_node, "beds": rbeds, "used": 0})
	# the farm village's houses, and the work spots by place
	_build_farm()
	var spots := _work_spots()
	var idx := 0
	var hh_father := {}
	var hh_mother := {}
	for role: Dictionary in ROLES:
		var place := String(role["where"])
		var place_spots: Array = spots.get(place, [])
		var n_role := int(role["n"])
		# where a place has two spots a head, each gets two of their own: the first is every other spot, the second the
		# nearest free one by the walk; otherwise both of a person's turns are at one spot (two clips there)
		var own_two := place_spots.size() >= 2 * n_role
		var taken := {}
		for k in n_role:
			taken[(k * 2) % maxi(1, place_spots.size())] = true
		for k in n_role:
			# a home with a free bed (rookery keepers first to the rookery; farmers as couples in the stilt houses)
			var home: Dictionary
			var hid: int
			if place == "farm" and not _farm_homes.is_empty():
				hid = 100 + (k / 2) % _farm_homes.size()
				home = _farm_homes[(k / 2) % _farm_homes.size()]
			else:
				hid = homes.size() - 1 if place == "rookery" else idx % (homes.size() - 1)
				home = homes[hid]
				if int(home["used"]) >= (home["beds"] as Array).size():
					for hi in homes.size():
						if int((homes[hi] as Dictionary)["used"]) < ((homes[hi] as Dictionary)["beds"] as Array).size():
							hid = hi
							home = homes[hi]
							break
			var bed: Vector3 = home["beds"][int(home["used"])]
			var slot := int(home["used"])
			home["used"] = slot + 1
			# a name: household heads first, kin for the rest (KSimNames: patronyms and clan names carry)
			var sex := "m" if (slot == 0) else ("f" if slot == 1 else ("m" if rng.randf() < 0.5 else "f"))
			var kin := {}
			if slot >= 2 and hh_father.has(hid) and hh_mother.has(hid):
				kin = KSimNames.make_household_kin(hh_father[hid], hh_mother[hid])
			var rank := "noble" if String(role["role"]) == "elder" else "common"
			var nrec: Dictionary = KSimNames.draw_person("skyroost", "sk_%02d" % idx, "beast_riders", sex, rank, kin)
			if slot == 0:
				hh_father[hid] = nrec
			elif slot == 1:
				hh_mother[hid] = nrec
			var wa: Dictionary
			var wb: Dictionary
			if own_two:
				wa = place_spots[k * 2]
				var best := -1
				var best_m := INF
				for si in place_spots.size():
					if taken.has(si):
						continue
					var m := _walk_m(wa, place_spots[si])
					if m < best_m:
						best_m = m
						best = si
				# a second spot only near the first (a deck away is a 20-minute ride each turn at the game's clock)
				if best >= 0 and best_m <= PAIR_NEAR_M:
					taken[best] = true
					wb = place_spots[best]
				else:
					wb = wa
			else:
				wa = place_spots[k % place_spots.size()]
				wb = wa
			people.append({
				"id": "sk_%02d" % idx, "role": role["role"], "tier": role["tier"],
				"person_name": String(nrec.get("typed", nrec.get("name", ""))), "name_gloss": nrec.get("gloss", ""),
				"name_culture": nrec.get("culture", ""), "sex": String(nrec.get("sex", sex)),
				"body": KSimNames.body_from_sex(String(nrec.get("sex", sex)), idx),
				"child": String(role["role"]) == "child", "farm": place == "farm",
				"home": home["node"], "home_at": home.get("at", bed), "bed": bed, "work": [wa, wb], "clips": role["clips"],
				"props": role["props"], "pos": bed, "yaw": rng.randf_range(0, TAU), "path": [], "path_ids": [], "path_kinds": [],
				"path_i": 0, "node_at": home["node"], "seg_ground": false, "goal": "", "act": "sleep",
				"clip": "sleep", "moving": false, "phase": rng.randf(),
			})
			idx += 1
	# seats: the tree's people round the hearth (and the council deck), the farmers round their threshing floor
	var fk := 0
	for i in people.size():
		var p: Dictionary = people[i]
		p["i"] = i
		if bool(p["farm"]):
			p["floor_seat"] = _floor_seat(p, fk)
			_farmers.append(p)
			fk += 1
		else:
			p["seat_k"] = _diners
			_diners += 1
			if not bool(p["child"]):
				p["chat_k"] = _grown
				_grown += 1
	for k in _farmers.size():
		_farmers[k]["talk_seat"] = _on_the_floor(k)
		_farmers[k]["moment"] = {"eat": _spread(k, _farmers.size()), "company": _spread(k, _farmers.size())}
	for p: Dictionary in people:
		if not bool(p["farm"]):
			var at_meal := _spread(int(p["seat_k"]), _diners)
			p["moment"] = {"eat": at_meal, "company": at_meal if bool(p["child"]) else _spread(int(p["chat_k"]), _grown)}
	_assign_lunch_seats()
	for p: Dictionary in people:
		p["slots"] = _schedule(p)


## Metres from standing at spot a to standing at spot b, along the walk graph.
func _walk_m(a: Dictionary, b: Dictionary) -> float:
	var pts := _leg_points(a["at"], int(a["node"]), b["at"], int(b["node"]))
	var m := 0.0
	for k in pts.size() - 1:
		m += (pts[k] as Vector3).distance_to(pts[k + 1])
	return m


## A farmer's seat at the threshing floor, on the bearing of their house (a couple side by side), facing the floor.
func _floor_seat(p: Dictionary, fk: int) -> Dictionary:
	var fl: Vector3 = sites.get("farm_floor")
	var hut: Vector3 = p["home_at"]
	var a := atan2(hut.z - fl.z, hut.x - fl.x) + (0.22 if fk % 2 == 0 else -0.22)
	var at := fl + Vector3(cos(a), 0, sin(a)) * FLOOR_SEAT_R
	at.y = ground.call("height_at", at.x, at.z)
	return {"at": at, "node": _ground_spot(at), "face": atan2(fl.x - at.x, fl.z - at.z)}


## Where each trade works: lists of {node, at, face} (face: the yaw to look while working).
func _work_spots() -> Dictionary:
	var out := {}
	var base: Vector3 = tree.get("base")
	var decks: Array = tree.get("decks")
	var rk: Dictionary = tree.get("rookery")
	# roost keepers at the perches
	var rs: Array = []
	for p: Dictionary in rk.get("perches", []):
		var at: Vector3 = p["at"]
		var inward := (Vector3(base.x, at.y, base.z) - at).normalized()
		var stand := at + inward * 4.4
		rs.append({"node": _nearest(stand, _deck_rings[_deck_rings.size() - 1]), "at": stand, "face": atan2(-inward.x, -inward.z)})
	out["rookery"] = rs
	# riggers at the deck rims (outer rail), facing out
	var ds: Array = []
	for di in decks.size():
		var d: Dictionary = decks[di]
		for k in 3:
			var a := TAU * (float(k) + 0.3 * float(di)) / 3.0 + 0.5
			var at := Vector3(base.x + cos(a) * (float(d["r_out"]) - 0.9), float(d["y"]), base.z + sin(a) * (float(d["r_out"]) - 0.9))
			ds.append({"node": _nearest(at, _deck_rings[di]), "at": at, "face": atan2(cos(a), sin(a))})
	out["decks"] = ds
	# cooks round the hearth on the second deck
	var hs: Array = []
	for k in 3:
		var a := TAU * float(k) / 3.0
		var at := hearth + Vector3(cos(a) * 1.4, 0, sin(a) * 1.4)
		hs.append({"node": _nearest(at, _deck_rings[1]), "at": at, "face": atan2(hearth.x - at.x, hearth.z - at.z)})
	out["hearth"] = hs
	# farmers in the dry fields and along the paddy bunds
	var fs: Array = []
	var fsite: Dictionary = layout.sites["farm"]
	var fc: Vector2 = fsite["at"]
	var fpr: float = fsite["pad"]
	for k in 10:
		var x := fc.x + fpr * 0.2 + float(k % 3) * 26.0 + float(k % 2) * 5.0 - 4.0
		var z := fc.y + 12.0 + float(k / 3 % 3) * 30.0 + 3.0
		var at := Vector3(x, ground.call("height_at", x, z), z)
		fs.append({"node": _ground_spot(at), "at": at, "face": float(k) * 1.3})
	for pc: Vector3 in sites.get("paddy_plots"):
		if fs.size() >= 20:
			break
		# on the bund's top (the water stands 0.08 m over the plot's highest ground, the bund 0.25 m over the water):
		# the ground under it is the paddy's floor, under the water
		var at := pc + Vector3(10.6, 0.25, 0)
		fs.append({"node": _ground_spot(at), "at": at, "face": -PI * 0.5})
	out["farm"] = fs
	# weavers on their platforms, by the hut door
	var ws: Array = []
	var platforms: Array = tree.get("platforms")
	for pi in platforms.size():
		var c: Vector3 = (platforms[pi] as Dictionary)["ctr"]
		var to_trunk := Vector3(base.x - c.x, 0, base.z - c.z).normalized()
		var at := c + to_trunk * 4.0 + to_trunk.cross(Vector3.UP) * 1.2
		ws.append({"node": _plat_nodes[pi], "at": at, "face": atan2(to_trunk.x, to_trunk.z)})
		# the second spot on the same platform (behind the hut, beside the limb, which comes up through the boards there), so a weaver's
		# circuit stays at home
		var at2 := c - to_trunk * 3.0 - to_trunk.cross(Vector3.UP) * 3.0
		ws.append({"node": _plat_nodes[pi], "at": at2, "face": atan2(-to_trunk.x, -to_trunk.z)})
	out["platforms"] = ws
	# children play on the first deck in three facing pairs (clear of ramp struts), elders sit in council on the third
	var cs: Array = []
	var d0: Dictionary = decks[0]
	var mid0 := (float(d0["r_in"]) + float(d0["r_out"])) * 0.5 + 0.5
	for pair_i in 3:
		var a0 := 0.55 + TAU * float(pair_i) / 3.0
		var two_c := _deck_seats([[a0 + 0.78 / mid0, mid0], [a0 - 0.78 / mid0, mid0]], float(d0["y"]))
		for side_i in 2:
			cs.append({"node": _nearest(two_c[side_i], _deck_rings[0]), "at": two_c[side_i], "face": _yaw_to(two_c[side_i], two_c[1 - side_i])})
	out["play"] = cs
	var es: Array = []
	# (the four of them in one ring, each looking at the one across; between the ramp's arrival and the lift, near their ways)
	var d2: Dictionary = decks[2]
	var mid2 := (float(d2["r_in"]) + float(d2["r_out"])) * 0.5 + 0.6
	var ring := Vector3(base.x + cos(2.55) * mid2, float(d2["y"]), base.z + sin(2.55) * mid2)
	for k in 4:
		var a := TAU * float(k) / 4.0 + 0.4
		var at := ring + Vector3(cos(a), 0, sin(a)) * 1.0
		es.append({"node": _nearest(at, _deck_rings[2]), "at": at, "face": _yaw_to(at, ring)})
	out["council"] = es
	return out


## A person's day, in order from breakfast: slots {act, start, end, at, node, face, clip, prop, early, leave}. `start` and
## `end` are the hours the act is meant to fill; `leave` is when the person sets off for it. Meals and bed are early
## (leave = start less the walk there, so they begin on time); work and company begin when the walk ends.
func _day(p: Dictionary) -> Array:
	var child: bool = p["child"]
	var wake := 6.0 if not child else 6.5
	var bed_t := 21.5 if not child else 20.0
	var w: Array = p["work"]
	var ph: float = p["phase"]
	var m0 := wake + 0.75
	# each work stretch is cut in two on a staggered hour, so the trade does not all move at once
	var s1 := clampf((m0 + 12.0) * 0.5 + (ph - 0.5), m0 + 0.5, 11.5)
	var s2 := clampf((12.75 + 18.0) * 0.5 + (ph - 0.5), 13.25, 17.5)
	var meal := _meal_seat(p)
	var lunch := meal
	# the midday meal where the morning ended when the walk to the meal's seat is long at this clock (a packed meal: far
	# workers do not walk back at noon; sim-integration section 3): the farmers in the field, the roost keepers at the
	# perches. Those who DO come to the hearth at noon sit in compact face-to-face pairs/trio (_lunch_seat) so nobody eats
	# across from an empty place.
	var wb: Dictionary = w[1]
	if bool(p["farm"]) or int(p.get("lunch_k", -1)) < 0:
		var pclip: String = str(PACKED_SITS[int(p["i"]) % PACKED_SITS.size()])
		lunch = {"at": wb["at"], "node": wb["node"], "face": wb["face"], "clip": pclip, "prop": _meal_prop(p, pclip)}
	else:
		lunch = _lunch_seat(p)
	var day: Array = [
		_slot("eat", wake, m0, meal, true),
		_slot("work", m0, s1, _work_place(p, 0), false),
		_slot("work", s1, 12.0, _work_place(p, 1), false),
		_slot("eat", 12.0, 12.75, lunch, true),
		_slot("work", 12.75, s2, _work_place(p, 1), false),
		_slot("work", s2, 18.0, _work_place(p, 0), false),
		_slot("eat", 18.0, 18.9, meal, true),
		_slot("company", 18.9, bed_t, _company_seat(p), false),
		_slot("sleep", bed_t, wake + 24.0, {"at": p["bed"], "node": p["home"], "face": p["yaw"], "clip": "sleep"}, true),
	]
	return day


static func _slot(act: String, start: float, end: float, place: Dictionary, early: bool) -> Dictionary:
	return {"act": act, "start": start, "end": end, "at": place["at"], "node": place["node"], "face": place["face"],
			"clip": place["clip"], "prop": place.get("prop", {}), "early": early, "leave": start}


func _work_place(p: Dictionary, which: int) -> Dictionary:
	var w: Dictionary = (p["work"] as Array)[which]
	return {"at": w["at"], "node": w["node"], "face": w["face"], "clip": (p["clips"] as Array)[which],
			"prop": (p["props"] as Array)[which]}


## The yaw of one at `at` who looks at `to`.
static func _yaw_to(at: Vector3, to: Vector3) -> float:
	return atan2(to.x - at.x, to.z - at.z)


## Breakfast and supper: the tree's people sit round the hearth deck's ring in two rows, each across from another and
## looking at them, the cooks by the fire; the farmers on their threshing floor.
func _meal_seat(p: Dictionary) -> Dictionary:
	if bool(p["farm"]):
		var fs: Dictionary = p["floor_seat"]
		var fclip: String = str(MEAL_SITS[int(p["i"]) % MEAL_SITS.size()])
		return {"at": fs["at"], "node": fs["node"], "face": fs["face"], "clip": fclip, "prop": _meal_prop(p, fclip)}
	var k: int = p["seat_k"]
	var base0: Vector3 = tree.get("base")
	var d1: Dictionary = (tree.get("decks") as Array)[1]
	var mid1 := (float(d1["r_in"]) + float(d1["r_out"])) * 0.5 + 0.6
	var ha := atan2(hearth.z - base0.z, hearth.x - base0.x)
	var a := ha + 0.34 + (TAU - 0.68) * (float(k / 2) + 0.5) / float(maxi(1, (_diners + 1) / 2))
	var two := _deck_seats([[a, mid1 + 1.1], [a, mid1 - 1.1]], hearth.y)
	var mclip: String = str(MEAL_SITS[k % MEAL_SITS.size()])
	return {"at": two[k % 2], "node": _nearest(two[k % 2], _deck_rings[1]), "face": _yaw_to(two[k % 2], two[1 - k % 2]), "clip": mclip, "prop": _meal_prop(p, mclip)}


## Determine which tree-folk walk to the hearth at noon (within LUNCH_WALK_H) and pack them into contiguous lunch_k
## slots so every noon diner sits face-to-face with another diner (pairs, plus a facing trio if odd).
func _assign_lunch_seats() -> void:
	var hearth_probe := {"at": hearth, "node": _nearest(hearth, _deck_rings[1])}
	var goers: Array = []
	for p: Dictionary in people:
		p["lunch_k"] = -1
		if bool(p["farm"]):
			continue
		var wb: Dictionary = (p["work"] as Array)[1]
		var wb_place := {"at": wb["at"], "node": wb["node"]}
		if _leg_h(p, wb_place, hearth_probe) <= LUNCH_WALK_H:
			goers.append(p)
	_lunch_diners = goers.size()
	for lk in range(_lunch_diners):
		(goers[lk] as Dictionary)["lunch_k"] = lk


## Compact noon seating right around the hearth fire: face-to-face pairs (and a 3-way facing circle for the last 3
## when the count is odd) so no one sits across from an empty place.
func _lunch_seat(p: Dictionary) -> Dictionary:
	var lk: int = int(p.get("lunch_k", 0))
	var n: int = maxi(1, _lunch_diners)
	var base0: Vector3 = tree.get("base")
	var d1: Dictionary = (tree.get("decks") as Array)[1]
	var mid1 := (float(d1["r_in"]) + float(d1["r_out"])) * 0.5 + 0.6
	var ha := atan2(hearth.z - base0.z, hearth.x - base0.x)
	var step_a := 1.85 / mid1
	var lclip: String = str(MEAL_SITS[lk % MEAL_SITS.size()])
	if n >= 3 and n % 2 == 1 and lk >= n - 3:
		var tri_i := lk - (n - 3)
		var pair_slots := (n - 3) / 2
		var a_tri := ha + 0.28 + float(pair_slots) * step_a
		var r_tri := 0.92
		var tri_spec := []
		for ti in 3:
			var ang := a_tri + TAU * float(ti) / 3.0
			tri_spec.append([a_tri + cos(ang) * r_tri / mid1, mid1 + sin(ang) * r_tri])
		var tri := _deck_seats(tri_spec, hearth.y)
		var ctr := (tri[0] + tri[1] + tri[2]) / 3.0
		return {"at": tri[tri_i], "node": _nearest(tri[tri_i], _deck_rings[1]), "face": _yaw_to(tri[tri_i], ctr), "clip": lclip, "prop": _meal_prop(p, lclip)}
	var pair_i := lk / 2
	var a := ha + 0.28 + float(pair_i) * step_a
	var two := _deck_seats([[a, mid1 + 1.1], [a, mid1 - 1.1]], hearth.y)
	return {"at": two[lk % 2], "node": _nearest(two[lk % 2], _deck_rings[1]), "face": _yaw_to(two[lk % 2], two[1 - lk % 2]), "clip": lclip, "prop": _meal_prop(p, lclip)}


## Where in a clip the k-th of n in a ring begins, 0 to 1: no two of them at the same moment of it, and whoever sits beside or across from another
## a good part of it away
static func _spread(k: int, n: int) -> float:
	var step := maxi(1, roundi(float(n) * 0.382))
	var a := step
	var b := n
	while b != 0:                                      # (a step that shares a factor with n would give some of them the same)
		var r := a % b
		a = b
		b = r
		if b == 0 and a > 1:
			step += 1
			a = step
			b = n
	return float(posmod(k * step, n)) / float(maxi(1, n))


## The evening's company: the tree's grown-ups on the elders' council deck, the farmers on their floor, the children by
## the hearth where they ate (their evening is an hour; a walk up a deck and back would take most of it). On the decks they
## talk two and two, face to face, both sitting or both standing; so do the farmers, a couple drawn together from their two seats.
func _company_seat(p: Dictionary) -> Dictionary:
	if bool(p["farm"]):
		return p["talk_seat"]
	if bool(p["child"]):
		var ms := _meal_seat(p)
		ms["clip"] = "sit_floor_talk" if int(p["seat_k"]) / 2 % 2 == 0 else "ual_talk"
		ms["prop"] = {}
		return ms
	var k2: int = p["chat_k"]
	var clip := "sit_floor_talk" if k2 / 2 % 2 == 0 else "ual_talk"      # (on the boards: there are no seats up there)
	var d: Dictionary = (tree.get("decks") as Array)[2]
	var mid := (float(d["r_in"]) + float(d["r_out"])) * 0.5 + 0.6
	var a2 := TAU * (float(k2 / 2) + 0.5) / float(maxi(1, (_grown + 1) / 2))
	var two := _deck_seats([[a2 + 0.65 / mid, mid], [a2 - 0.65 / mid, mid]], float(d["y"]))
	return {"at": two[k2 % 2], "node": _nearest(two[k2 % 2], _deck_rings[2]), "face": _yaw_to(two[k2 % 2], two[1 - k2 % 2]), "clip": clip}


## The k-th farmer's place in the evening: with the one of their couple (the next to them round the floor), COMPANY_M apart. One
## left over keeps their seat and looks over the floor. (Once, in setup: each is a spot of its own on the walk graph.)
func _on_the_floor(k: int) -> Dictionary:
	var clip := "sit_floor_talk" if k / 2 % 2 == 0 else "ual_talk"
	var fs: Dictionary = _farmers[k]["floor_seat"]
	if (k ^ 1) >= _farmers.size():
		return {"at": fs["at"], "node": fs["node"], "face": fs["face"], "clip": clip}
	var a: Vector3 = fs["at"]
	var b: Vector3 = (_farmers[k ^ 1]["floor_seat"] as Dictionary)["at"]
	var at := (a + b) * 0.5 + (a - b).normalized() * COMPANY_M * 0.5
	at.y = ground.call("height_at", at.x, at.z)
	return {"at": at, "node": _ground_spot(at), "face": _yaw_to(at, b), "clip": clip}


## Places on a deck of height y, `at` as [bearing, metres from the trunk's middle] each; or all of them so much further round it that no strut
## of the ramp comes up through the boards, and whoever is there.
func _deck_seats(at: Array, y: float) -> Array[Vector3]:
	var base: Vector3 = tree.get("base")
	var out: Array[Vector3] = []
	for m: float in [0.0, 0.25, -0.25, 0.5, -0.5, 0.75, -0.75, 1.0, -1.0]:
		out.clear()
		var clear := true
		for p: Array in at:
			var a := float(p[0]) + m / float(p[1])
			out.append(Vector3(base.x + cos(a) * float(p[1]), y, base.z + sin(a) * float(p[1])))
			for s: Array in tree.get("struts"):
				var near := Geometry3D.get_closest_points_between_segments(out[-1], out[-1] + Vector3.UP * 1.3, s[0], s[1])
				clear = clear and near[0].distance_to(near[1]) > 0.65
		if clear:
			break
	return out


## The day with its leaving hours set from the walks at this clock. A slot never begins before the one before it.
func _schedule(p: Dictionary) -> Array:
	var day := _day(p)
	var n := day.size()
	for k in n:
		var s: Dictionary = day[k]
		if lead and bool(s["early"]):
			var prev: Dictionary = day[(k - 1 + n) % n]
			s["leave"] = float(s["start"]) - _leg_h(p, prev, s)
	for k in range(1, n):
		var s: Dictionary = day[k]
		s["leave"] = maxf(float(s["leave"]), float((day[k - 1] as Dictionary)["leave"]) + 0.05)
	return day


## Re-plan everyone's day for another clock (game seconds a world second).
func set_clock(x: float) -> void:
	clock_x = x
	_assign_lunch_seats()
	for p: Dictionary in people:
		p["slots"] = _schedule(p)


func _spd(p: Dictionary) -> float:
	return CHILD_MPS if bool(p["child"]) else KGP.TOWN_WALK_MPS


## The points a walk from standing at a_at (by node a) to b_at (by node b) passes, as _move walks them.
func _leg_points(a_at: Vector3, a: int, b_at: Vector3, b: int) -> Array:
	var pts: Array = [a_at]
	for id in astar.get_id_path(a, b):
		pts.append(node_pos[id])
	pts.append(b_at)
	return pts


## The walk from slot a's place to slot b's, in game hours at this clock (a tenth and a game minute to spare).
func _leg_h(p: Dictionary, a: Dictionary, b: Dictionary) -> float:
	var pts := _leg_points(a["at"], int(a["node"]), b["at"], int(b["node"]))
	var spd := _spd(p)
	var s := 0.0
	for k in pts.size() - 1:
		var d: Vector3 = (pts[k + 1] as Vector3) - (pts[k] as Vector3)
		if Vector2(d.x, d.z).length() < 0.3 and absf(d.y) > 0.5:
			s += absf(d.y) / LIFT_MPS
		else:
			s += d.length() / spd
	return s * clock_x / 3600.0 * 1.1 + 1.0 / 60.0


## What a person should be doing at `hour`: the slot they have set off for (or are in).
func plan_for(p: Dictionary, hour: float) -> Dictionary:
	var day: Array = p["slots"]
	var h := fposmod(hour, 24.0)
	if h < float((day[0] as Dictionary)["leave"]):
		h += 24.0
	var cur: Dictionary = day[0]
	for s: Dictionary in day:
		if float(s["leave"]) <= h:
			cur = s
		else:
			break
	return cur


## The slot the clock says a person should be in at `hour` (its start to its end, walks not allowed for): what the tests
## measure a person against.
func scheduled(p: Dictionary, hour: float) -> Dictionary:
	var day: Array = p["slots"]
	var h := fposmod(hour, 24.0)
	if h < float((day[0] as Dictionary)["start"]):
		h += 24.0
	for s: Dictionary in day:
		if h >= float(s["start"]) and h < float(s["end"]):
			return s
	return day[day.size() - 1]


## Put everyone straight where the hour says (for a scene that starts mid-day, and for shots).
func warp(hour: float) -> void:
	_sim_day = int(floor(hour / 24.0))
	for p: Dictionary in people:
		var pl := plan_for(p, hour)
		p["pos"] = pl["at"]
		p["nav_pos"] = pl["at"]
		p["yaw"] = pl["face"]
		p["face"] = pl["face"]
		p["path"] = []
		p["path_ids"] = []
		p["path_kinds"] = []
		p["path_i"] = 0
		p["goal"] = _goal_key(pl)
		p["act"] = pl["act"]
		p["clip"] = pl["clip"]
		p["prop"] = _meal_prop(p, String(pl["clip"])) if String(pl["act"]) == "eat" else pl["prop"]
		p["served_goal"] = p["goal"] if String(pl["act"]) == "eat" else ""
		p["moving"] = false
		p["node_at"] = pl["node"]
		p["seg_ground"] = node_kind[int(pl["node"])] == "ground"
	_last_hour = hour


static func _goal_key(pl: Dictionary) -> String:
	return "%s|%s" % [pl["act"], pl["at"]]


func step(dt: float, hour: float, cam_pos: Vector3) -> void:
	if _last_hour < 0.0:
		warp(hour)
	var day_n := int(floor(hour / 24.0))
	if day_n != _sim_day:
		_sim_day = day_n
		# Daily harvest from the 10 farmers replenishes granary & hearth stores within container capacity
		if day_n > _last_harvest_day:
			_last_harvest_day = day_n
			add_food("granary", "grain", 20.0)
			add_food("hearth", "grain", 36.0)
			add_food("hearth", "meat", 12.0)
	for p: Dictionary in people:
		var pl := plan_for(p, hour)
		var key := _goal_key(pl)
		if key != String(p["goal"]):
			p["goal"] = key
			p["act"] = pl["act"]
			p["clip"] = pl["clip"]
			p["prop"] = {} if String(pl["act"]) == "eat" else pl["prop"]
			p["served_goal"] = ""
			p["face"] = pl["face"]
			_route(p, pl)
		_move(p, dt)
		if String(p["act"]) == "eat" and not bool(p["moving"]) and String(p.get("served_goal", "")) != "%d|%s" % [_sim_day, key]:
			p["served_goal"] = "%d|%s" % [_sim_day, key]
			var store_id := _meal_store_for(p)
			if take_food(store_id, MEAL_KG) >= MEAL_KG - 1e-4:
				meals_served += 1
				var clip_s := String(p["clip"])
				p["prop"] = {"R": "scyvoi_kumis_horn_flask", "L": "bread"} if clip_s == "sit_floor_drink" else {"R": "bowl", "L": "bread"}
			else:
				p["prop"] = {}
	_separate_walkers(dt)
	_last_hour = hour
	_sync_crowd(dt, cam_pos)


## A new walk starts from the last node the person passed (node_at), never from where they were going: a change of
## plan on the way turns them back along the edge they are on, not straight across the valley to a place they never
## reached. Each walker gets a deterministic lateral lane offset along non-lift waypoints so people do not walk
## through the exact same centerline.
func _route(p: Dictionary, pl: Dictionary) -> void:
	var ids := astar.get_id_path(int(p["node_at"]), int(pl["node"]))
	var lanes: Array[float] = [-0.55, -0.18, 0.18, 0.55]
	var lane: float = lanes[int(p["i"]) % 4]
	var base0: Vector3 = tree.get("base")
	var decks: Array = tree.get("decks")
	var path: Array = []
	var pids: Array = []
	var kinds: Array = []
	for k in ids.size():
		var id: int = int(ids[k])
		var pt: Vector3 = node_pos[id]
		var kd: String = node_kind[id]
		# Apply lateral lane offset to intermediate deck/ground walking nodes (never lifts, bridges or endpoints)
		if (kd == "ground" or kd == "deck") and k > 0 and k < ids.size() - 1:
			var prev_p: Vector3 = node_pos[int(ids[k - 1])]
			var next_p: Vector3 = node_pos[int(ids[k + 1])]
			var prev_kd: String = node_kind[int(ids[k - 1])]
			var next_kd: String = node_kind[int(ids[k + 1])]
			if prev_kd != "lift" and next_kd != "lift":
				var seg := Vector3(next_p.x - prev_p.x, 0.0, next_p.z - prev_p.z)
				if seg.length_squared() > 0.04:
					var perp := Vector3(-seg.z, 0.0, seg.x).normalized()
					var scale_l := 0.85 if kd == "ground" else 0.65
					var cand := pt + perp * (lane * scale_l)
					if kd == "ground":
						cand.y = float(ground.call("height_at", cand.x, cand.z))
					else:
						# Keep deck walkers safely inside deck planking bounds
						for d: Dictionary in decks:
							if absf(pt.y - float(d["y"])) < 0.35:
								var rv := Vector2(cand.x - base0.x, cand.z - base0.z)
								var rlen := rv.length()
								var r_lo := float(d["r_in"]) + 0.65
								var r_hi := float(d["r_out"]) - 0.65
								if rlen > 0.1 and (rlen < r_lo or rlen > r_hi):
									var r2 := clampf(rlen, r_lo, r_hi)
									cand.x = base0.x + rv.x / rlen * r2
									cand.z = base0.z + rv.y / rlen * r2
								break
					pt = cand
		path.append(pt)
		pids.append(id)
		kinds.append(kd)
	path.append(pl["at"])
	pids.append(-1)
	kinds.append(node_kind[int(pl["node"])])
	p["path"] = path
	p["path_ids"] = pids
	p["path_kinds"] = kinds
	p["path_i"] = 0


## Keep moving walkers clear of one another on the same level without perturbing their nav_pos progress
## (so lifts, arrivals and walk durations stay exact while drawn positions never overlap).
func _separate_walkers(_dt: float) -> void:
	var n := people.size()
	var base0: Vector3 = tree.get("base")
	var decks: Array = tree.get("decks")
	for _pass in 8:
		var any_hit := false
		for i in range(n):
			var p: Dictionary = people[i]
			if not bool(p["moving"]):
				continue
			var pp: Vector3 = p["pos"]
			for j in range(i + 1, n):
				var q: Dictionary = people[j]
				if not bool(q["moving"]):
					continue
				var qp: Vector3 = q["pos"]
				if absf(pp.y - qp.y) > 1.25:
					continue
				var d2 := Vector2(qp.x - pp.x, qp.z - pp.z)
				var dist := d2.length()
				if dist >= WALK_SEP_M:
					continue
				any_hit = true
				var push_dir: Vector2
				if dist > 0.02:
					push_dir = d2 / dist
				else:
					# Coincident walkers: push tangentially around the trunk on decks (never radially into the rail)
					var rv0 := Vector2(pp.x - base0.x, pp.z - base0.z)
					if not bool(p.get("seg_ground", false)) and rv0.length() > 1.0:
						push_dir = Vector2(-rv0.y, rv0.x).normalized() * (1.0 if (i + j) % 2 == 0 else -1.0)
					else:
						var h := float(p.get("yaw", 0.0)) + PI * 0.5 + float((i * 7 + j * 13) % 5 - 2) * 0.15
						push_dir = Vector2(cos(h), sin(h)) * (1.0 if (i + j) % 2 == 0 else -1.0)
				var step_n := (WALK_SEP_M - dist) * 0.55 + 0.01
				pp.x -= push_dir.x * step_n
				pp.z -= push_dir.y * step_n
				qp.x += push_dir.x * step_n
				qp.z += push_dir.y * step_n
				for w_idx in 2:
					var w: Dictionary = p if w_idx == 0 else q
					var wp: Vector3 = pp if w_idx == 0 else qp
					if bool(w.get("seg_ground", false)):
						wp.y = float(ground.call("height_at", wp.x, wp.z))
					else:
						for d: Dictionary in decks:
							if absf(wp.y - float(d["y"])) < 0.35:
								var rv := Vector2(wp.x - base0.x, wp.z - base0.z)
								var rlen := rv.length()
								var r_lo := float(d["r_in"]) + 0.55
								var r_hi := float(d["r_out"]) - 0.55
								if rlen >= float(d["r_in"]) - 1.5 and rlen <= float(d["r_out"]) + 1.5 and (rlen < r_lo or rlen > r_hi):
									var r2 := clampf(rlen, r_lo, r_hi)
									wp.x = base0.x + rv.x / rlen * r2
									wp.z = base0.z + rv.y / rlen * r2
								break
					w["pos"] = wp
				pp = p["pos"]
		if not any_hit:
			break


## Reaching path point i: it becomes the node the person is at, and the next edge follows the drawn ground if both its
## ends are ground nodes.
func _arrive(p: Dictionary, i: int) -> void:
	p["path_i"] = i + 1
	var pids: Array = p["path_ids"]
	var kinds: Array = p["path_kinds"]
	if int(pids[i]) >= 0:
		p["node_at"] = int(pids[i])
	if i + 1 < kinds.size():
		p["seg_ground"] = String(kinds[i]) == "ground" and String(kinds[i + 1]) == "ground"
	else:
		p["seg_ground"] = String(kinds[i]) == "ground"


## Walk dt along the path, through as many points as the time reaches (a long step does not lose the rest of its
## time at each point). A vertical edge (the lift) rides at the lift's speed; an edge between two ground nodes follows
## the drawn ground.
func _move(p: Dictionary, dt: float) -> void:
	var path: Array = p["path"]
	var i: int = p["path_i"]
	if i >= path.size():
		p["moving"] = false
		p["pos"] = p.get("nav_pos", p["pos"])
		p["yaw"] = lerp_angle(float(p["yaw"]), float(p.get("face", p["yaw"])), clampf(dt * 4.0, 0.0, 1.0))
		return
	var pos: Vector3 = p.get("nav_pos", p["pos"])
	var spd := _spd(p)
	var t_left := dt
	var walking := true
	while t_left > 0.0 and i < path.size():
		var tgt: Vector3 = path[i]
		var to := tgt - pos
		var lift := Vector2(to.x, to.z).length() < 0.3 and absf(to.y) > 0.5
		var v := LIFT_MPS if lift else spd
		walking = not lift
		var need := (absf(to.y) if lift else to.length()) / v
		if need <= t_left:
			pos = tgt
			t_left -= need
			_arrive(p, i)
			i += 1
		else:
			if lift:
				pos.y += signf(to.y) * v * t_left
			else:
				pos += to.normalized() * v * t_left
				p["yaw"] = atan2(to.x, to.z)
			t_left = 0.0
	# on the way along a ground edge: on the drawn ground; arrived: exactly at the place (a bund's top, a deck)
	if bool(p["seg_ground"]) and i < path.size():
		pos.y = ground.call("height_at", pos.x, pos.z)
	p["nav_pos"] = pos
	p["pos"] = pos
	p["moving"] = walking and i < path.size()


## People on the way, away from the tree and the farm's houses, more than 0.3 m off the drawn ground: must be 0 (a walk
## that left its graph goes through the air). Those standing at their place are not counted (a paddy's bund).
func airborne_walkers() -> int:
	var base: Vector3 = tree.get("base")
	var n := 0
	for p: Dictionary in people:
		if int(p["path_i"]) >= (p["path"] as Array).size():
			continue
		var pos: Vector3 = p["pos"]
		if Vector2(pos.x - base.x, pos.z - base.z).length() < _tree_reach:
			continue
		var by_house := false
		for h: Dictionary in _farm_homes:
			var at: Vector3 = h["at"]
			if Vector2(pos.x - at.x, pos.z - at.z).length() < 6.5:
				by_house = true
		if by_house:
			continue
		if absf(pos.y - float(ground.call("height_at", pos.x, pos.z))) > 0.3:
			n += 1
	return n


# ------------------------------------------------------------------------------------------------------------------
# The crowd (KratorSimCrowd external pool)

func _spawn_crowd() -> void:
	crowd = KratorSimCrowd.new()
	crowd.name = "SkyroostCrowd"
	crowd.set("mode", "skywatch")
	crowd.set("external_sim_driven", true)
	crowd.set("cloth_hero_dist", 6.5)
	crowd.set("mid_mesh_dist", 20.0)
	crowd.set("far_mesh_dist", 24.0)
	crowd.set("far_share_dist", 36.0)
	crowd.set("near_ik_max", 4)
	crowd.set("cull_dist", 120.0)
	# typed: KratorSimCrowd.spawn_specs is Array[Dictionary], and set() with a plain Array is dropped silently
	var specs: Array[Dictionary] = []
	for i in people.size():
		var p: Dictionary = people[i]
		var spec := {"id": p["id"], "people": "beast_riders", "tier": p["tier"], "body": p["body"],
				"seed": 8800 + i * 71, "priority": false, "schedules": {"day": [{"pos": p["pos"], "act": "idle"}]},
				"talk_name": p["person_name"], "label": "%s · %s" % [p["person_name"], p["role"]]}
		if bool(p["child"]):
			spec["age"] = 9
		specs.append(spec)
		_person[p["id"]] = p
	crowd.set("spawn_specs", specs)
	add_child(crowd)
	if crowd.has_method("flush_spawns"):
		crowd.call("flush_spawns")


func figures() -> int:
	if crowd == null:
		return 0
	return (crowd.get("npcs") as Array).size()


func _sync_crowd(dt: float, cam_pos: Vector3) -> void:
	if crowd == null:
		return
	var npcs: Array = crowd.get("npcs")
	for i in npcs.size():
		var e: Dictionary = npcs[i]
		var p: Dictionary = _person[String(e["id"])]
		e["exact_y"] = true
		e["world_pos"] = p["pos"]
		e["yaw"] = p["yaw"]
		e["moving"] = p["moving"]
		e["move_clip"] = "walk"
		e["idle_clip"] = p["clip"]
		e["on_ground"] = KCharGround.sits(String(p["clip"]))
		if (p["moment"] as Dictionary).has(p["act"]):
			e["moment"] = p["moment"][p["act"]]
		else:
			e.erase("moment")
		_bound[i] = true
		var prop: Dictionary = p.get("prop", {})
		if (p["pos"] as Vector3).distance_to(cam_pos) < 30.0 and not bool(p["moving"]):
			_sync_prop(e, prop, String(p["clip"]))
		else:
			_sync_prop(e, {}, String(p["clip"]))
	crowd.call("step_external_pool", dt, cam_pos, _bound)


static func _sync_prop(e: Dictionary, spec: Dictionary, clip: String = "") -> void:
	var fig: Variant = e.get("fig")
	if fig == null:
		return
	if spec.is_empty():
		if String(e.get("last_hold_sig", "")) != "":
			e["last_hold_sig"] = ""
			fig.call("hold", {})
		return
	var use_spec: Dictionary = spec
	if clip != "" and fig.has_method("hold_for"):
		var lifted: Dictionary = fig.call("hold_for", clip, spec)
		if not lifted.is_empty():
			use_spec = lifted
	KratorSimCrowd._equip_valid_hold(fig, use_spec, e)


## People asleep and not on their bed (more than 0.45 m off it): must be 0.
func off_bed_sleepers() -> int:
	var n := 0
	for p: Dictionary in people:
		if String(p["act"]) == "sleep" and (p["pos"] as Vector3).distance_to(p["bed"] as Vector3) > 0.45:
			n += 1
	return n


func find_by_name(q: String) -> Array:
	var out: Array = []
	for p: Dictionary in people:
		if String(p["person_name"]).to_lower().contains(q.to_lower()):
			out.append(p)
	return out
