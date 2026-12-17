extends Node3D
## Skyroost's townsfolk: forty Wingclaw (Bįtł'aa) Beast Riders who live in the Great Tree's platform huts and the
## rookery, each with a deterministic `riders` name (KSimNames), a household, a bed, a trade with two work spots,
## and a day: sleep, a meal at the hearth on the second deck, work, a midday meal, work, the evening meal, company.
## They walk a graph of the tree (ramps, decks, bridges, the lift) and the ground to the farm, embodied as
## KCharFigure figures through KratorSimCrowd's external pool.
##
##   var t := SkTown.new(); t.setup(layout, ground, tree, sites); add_child(t)
##   t.step(dt, hour, cam_pos)        # each frame; hour 0..24
##
## The day is Town Lite (ASSET-PACK-PLANS.md 1.3): a home, a job at a place, places that fill needs, a schedule.

const SkLayout := preload("res://skyroost/sk_layout.gd")
const SkTree := preload("res://skyroost/sk_tree.gd")
const KSimNames := preload("res://krator/ksim_names.gd")

const WALK_MPS := 1.4
const CHILD_MPS := 1.8
const LIFT_MPS := 2.5

## Roles: count, trade key, clips and props at the two work spots, where they work, the crowd tier.
const ROLES := [
	{"role": "roost keeper", "n": 6, "where": "rookery", "clips": ["sweep", "ual_water"], "props": [{}, {"R": "bucket"}], "tier": "lancer"},
	{"role": "rigger", "n": 6, "where": "decks", "clips": ["ual_repair", "hammer_anvil"], "props": [{"R": "hammer"}, {"R": "hammer"}], "tier": "trade"},
	{"role": "cook", "n": 3, "where": "hearth", "clips": ["ual_pickup_table", "craft_bench"], "props": [{}, {}], "tier": "peasant"},
	{"role": "farmer", "n": 10, "where": "farm", "clips": ["ual_plant", "ual_water"], "props": [{"R": "hoe"}, {"R": "bucket"}], "tier": "peasant"},
	{"role": "weaver", "n": 5, "where": "platforms", "clips": ["craft_bench", "ual_repair"], "props": [{}, {}], "tier": "trade"},
	{"role": "child", "n": 6, "where": "play", "clips": ["laugh_stand", "pick_up"], "props": [{}, {}], "tier": "peasant"},
	{"role": "elder", "n": 4, "where": "council", "clips": ["ual_sit_talk", "ual_talk"], "props": [{}, {}], "tier": "noble"},
]

var layout: SkLayout
var ground: RefCounted
var tree: RefCounted
var sites: RefCounted
var astar := AStar3D.new()
var node_pos: Array[Vector3] = []
var node_kind: Array[String] = []      # "walk", "ground", "lift"
var people: Array = []                 # see _make_people
var crowd: Node = null
var hearth := Vector3.ZERO
var _bound := {}
var _last_hour := -1.0


func setup(l: SkLayout, g: RefCounted, t: RefCounted, s: RefCounted) -> void:
	layout = l
	ground = g
	tree = t
	sites = s


func _ready() -> void:
	_build_graph()
	_build_hearth()
	_make_people()
	_spawn_crowd()
	_build_lights()


var lights: Array = []     # {light, kind}: the hearth fire and the council deck's lanterns


## Warm lights that only burn when someone is awake by them after dark (2600 K): the hearth fire while people eat
## round it, the council deck's lanterns while people keep company there. Nobody there, or asleep: dark.
func _build_lights() -> void:
	var fire := OmniLight3D.new()
	fire.name = "HearthFire"
	fire.light_color = Color(1.0, 0.62, 0.32)
	fire.light_energy = 2.4
	fire.omni_range = 11.0
	fire.shadow_enabled = false
	fire.position = hearth + Vector3(0, 0.7, 0)
	add_child(fire)
	lights.append({"light": fire, "act": "eat"})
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
		lights.append({"light": lamp, "act": "company"})


## Lights on where people are awake at their place after dark (sun below 6 degrees).
func sync_lights(sun_alt_rad: float) -> void:
	var dark := sun_alt_rad < 0.1
	var acts := {}
	for p: Dictionary in people:
		if not bool(p["moving"]):
			acts[String(p["act"])] = true
	for l: Dictionary in lights:
		(l["light"] as Light3D).visible = dark and acts.has(String(l["act"]))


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


## A ground node at p (on the drawn ground), linked straight to the ramp's foot (the walk across the valley floor) and
## to every other ground spot within 220 m (so a farmer moving between two fields walks between them, not back to
## the tree and out again).
func _ground_spot(p: Vector3) -> int:
	var q := Vector3(p.x, ground.call("height_at", p.x, p.z), p.z)
	var id := _add_node(q, "ground")
	_link(id, ground_node)
	for j in node_pos.size() - 1:
		if node_kind[j] == "ground" and j != ground_node and node_pos[j].distance_to(q) < 220.0:
			_link(id, j)
	return id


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
	# work spots by place
	var spots := _work_spots()
	var idx := 0
	var hh_father := {}
	var hh_mother := {}
	for role: Dictionary in ROLES:
		for k in int(role["n"]):
			# a home with a free bed (rookery keepers first to the rookery)
			var home: Dictionary = homes[homes.size() - 1] if String(role["where"]) == "rookery" else homes[idx % (homes.size() - 1)]
			if int(home["used"]) >= (home["beds"] as Array).size():
				for h: Dictionary in homes:
					if int(h["used"]) < (h["beds"] as Array).size():
						home = h
						break
			var bed: Vector3 = home["beds"][int(home["used"])]
			var slot := int(home["used"])
			home["used"] = slot + 1
			# a name: household heads first, kin for the rest (KSimNames: patronyms and clan names carry)
			var hid := homes.find(home)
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
			var place_spots: Array = spots.get(String(role["where"]), [])
			var wa: Dictionary = place_spots[(k * 2) % place_spots.size()]
			var wb: Dictionary = place_spots[(k * 2 + 1) % place_spots.size()]
			people.append({
				"id": "sk_%02d" % idx, "role": role["role"], "tier": role["tier"],
				"person_name": String(nrec.get("typed", nrec.get("name", ""))), "name_gloss": nrec.get("gloss", ""),
				"name_culture": nrec.get("culture", ""), "sex": String(nrec.get("sex", sex)),
				"body": KSimNames.body_from_sex(String(nrec.get("sex", sex)), idx),
				"child": String(role["role"]) == "child",
				"home": home["node"], "bed": bed, "work": [wa, wb], "clips": role["clips"], "props": role["props"],
				"pos": bed, "yaw": rng.randf_range(0, TAU), "path": [], "path_i": 0, "goal": "", "act": "sleep",
				"clip": "sleep", "moving": false, "phase": rng.randf(),
			})
			idx += 1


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
		var at := pc + Vector3(10.6, 0, 0)
		at.y = ground.call("height_at", at.x, at.z)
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
		# the second spot on the same platform (the far side of the hut), so a weaver's circuit stays at home
		var at2 := c - to_trunk * 4.0 - to_trunk.cross(Vector3.UP) * 1.0
		ws.append({"node": _plat_nodes[pi], "at": at2, "face": atan2(-to_trunk.x, -to_trunk.z)})
	out["platforms"] = ws
	# children play on the first deck, elders sit in council on the third
	var cs: Array = []
	for k in 6:
		var a := TAU * float(k) / 6.0
		var d: Dictionary = decks[0]
		var at := Vector3(base.x + cos(a) * (float(d["r_out"]) - 2.5), float(d["y"]), base.z + sin(a) * (float(d["r_out"]) - 2.5))
		cs.append({"node": _nearest(at, _deck_rings[0]), "at": at, "face": a})
	out["play"] = cs
	var es: Array = []
	for k in 4:
		var a := TAU * float(k) / 4.0 + 0.4
		var d: Dictionary = decks[2]
		var mid := (float(d["r_in"]) + float(d["r_out"])) * 0.5 + 0.6
		var at := Vector3(base.x + cos(a) * mid, float(d["y"]), base.z + sin(a) * mid)
		es.append({"node": _nearest(at, _deck_rings[2]), "at": at, "face": a + PI * 0.5})
	out["council"] = es
	return out


## What a person should be doing at `hour`: {act, at, node, face, clip, prop}.
func plan_for(p: Dictionary, hour: float) -> Dictionary:
	var h := fposmod(hour, 24.0)
	var child: bool = p["child"]
	var wake := 6.0 if not child else 6.5
	var bed_t := 21.5 if not child else 20.0
	if h < wake or h >= bed_t:
		return {"act": "sleep", "at": p["bed"], "node": p["home"], "face": float(p["yaw"]), "clip": "sleep", "prop": {}}
	# meals on the hearth deck: everyone sits round the deck's ring, two rows (inner and outer), the cooks by the fire
	for meal: Array in [[wake, wake + 0.75], [12.0, 12.75], [18.0, 18.9]]:
		if h >= float(meal[0]) and h < float(meal[1]):
			var k: int = people.find(p)
			var base0: Vector3 = tree.get("base")
			var d1: Dictionary = (tree.get("decks") as Array)[1]
			var mid1 := (float(d1["r_in"]) + float(d1["r_out"])) * 0.5 + 0.6
			var ha := atan2(hearth.z - base0.z, hearth.x - base0.x)
			var a := ha + 0.45 + (TAU - 0.9) * (float(k) + 0.5) / float(maxi(1, people.size()))
			var rr := mid1 + (1.1 if k % 2 == 0 else -1.1)
			var at := Vector3(base0.x + cos(a) * rr, hearth.y, base0.z + sin(a) * rr)
			return {"act": "eat", "at": at, "node": _nearest(at, _deck_rings[1]), "face": a + PI * 0.5,
					"clip": "sit_floor", "prop": {}}
	if h >= 18.9:
		# company: the elders' council deck, sitting and talking
		var k2: int = people.find(p)
		var d: Dictionary = (tree.get("decks") as Array)[2]
		var base: Vector3 = tree.get("base")
		var a2 := TAU * float(k2) / float(people.size())
		var mid := (float(d["r_in"]) + float(d["r_out"])) * 0.5 + 0.6
		var at2 := Vector3(base.x + cos(a2) * mid, float(d["y"]), base.z + sin(a2) * mid)
		return {"act": "company", "at": at2, "node": _nearest(at2, _deck_rings[2]), "face": a2 + PI * 0.5,
				"clip": "ual_sit_talk" if k2 % 2 == 0 else "ual_talk", "prop": {}}
	# work: alternate between the two spots on a staggered phase, so part of the trade is always on the move
	var which := int(fposmod(h * 1.5 + float(p["phase"]) * 2.0, 2.0))
	var w: Dictionary = (p["work"] as Array)[which]
	return {"act": "work", "at": w["at"], "node": w["node"], "face": w["face"], "clip": (p["clips"] as Array)[which],
			"prop": (p["props"] as Array)[which]}


## Put everyone straight where the hour says (for a scene that starts mid-day, and for shots).
func warp(hour: float) -> void:
	for p: Dictionary in people:
		var pl := plan_for(p, hour)
		p["pos"] = pl["at"]
		p["yaw"] = pl["face"]
		p["path"] = []
		p["goal"] = _goal_key(pl)
		p["act"] = pl["act"]
		p["clip"] = pl["clip"]
		p["prop"] = pl["prop"]
		p["moving"] = false
		p["node_at"] = pl["node"]
	_last_hour = hour


static func _goal_key(pl: Dictionary) -> String:
	return "%s|%s" % [pl["act"], pl["at"]]


func step(dt: float, hour: float, cam_pos: Vector3) -> void:
	if _last_hour < 0.0:
		warp(hour)
	for p: Dictionary in people:
		var pl := plan_for(p, hour)
		var key := _goal_key(pl)
		if key != String(p["goal"]):
			p["goal"] = key
			p["act"] = pl["act"]
			p["clip"] = pl["clip"]
			p["prop"] = pl["prop"]
			p["face"] = pl["face"]
			var from := int(p.get("node_at", _nearest(p["pos"], range(node_pos.size()))))
			var ids := astar.get_id_path(from, int(pl["node"]))
			var path: Array = []
			for id in ids:
				path.append(node_pos[id])
			path.append(pl["at"])
			p["path"] = path
			p["path_i"] = 0
			p["node_at"] = pl["node"]
		_move(p, dt)
	_last_hour = hour
	_sync_crowd(dt, cam_pos)


func _move(p: Dictionary, dt: float) -> void:
	var path: Array = p["path"]
	var i: int = p["path_i"]
	if i >= path.size():
		p["moving"] = false
		p["yaw"] = lerp_angle(float(p["yaw"]), float(p.get("face", p["yaw"])), clampf(dt * 4.0, 0.0, 1.0))
		return
	var pos: Vector3 = p["pos"]
	var tgt: Vector3 = path[i]
	var spd := CHILD_MPS if bool(p["child"]) else WALK_MPS
	var to := tgt - pos
	var horiz := Vector2(to.x, to.z).length()
	# a vertical step (the lift) rides at the lift's speed
	if horiz < 0.3 and absf(to.y) > 0.5:
		pos.y += signf(to.y) * minf(absf(to.y), LIFT_MPS * dt)
		if absf(tgt.y - pos.y) < 0.05:
			p["path_i"] = i + 1
		p["pos"] = pos
		p["moving"] = false
		return
	var step_l := spd * dt
	if to.length() <= step_l:
		pos = tgt
		p["path_i"] = i + 1
	else:
		pos += to.normalized() * step_l
		p["yaw"] = atan2(to.x, to.z)
	# on the ground the walk follows the drawn surface
	if pos.y < float(tree.get("base").y) + 1.0 or node_kind[mini(i, node_kind.size() - 1)] == "ground":
		var gy: float = ground.call("height_at", pos.x, pos.z)
		if absf(pos.y - gy) < 6.0:
			pos.y = gy
	p["pos"] = pos
	p["moving"] = true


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
	for i in mini(npcs.size(), people.size()):
		var e: Dictionary = npcs[i]
		var p: Dictionary = people[i]
		e["exact_y"] = true
		e["world_pos"] = p["pos"]
		e["yaw"] = p["yaw"]
		e["moving"] = p["moving"]
		e["move_clip"] = "walk"
		e["idle_clip"] = p["clip"]
		_bound[i] = true
		var prop: Dictionary = p.get("prop", {})
		if (p["pos"] as Vector3).distance_to(cam_pos) < 30.0 and not bool(p["moving"]):
			_sync_prop(e, prop)
		else:
			_sync_prop(e, {})
	crowd.call("step_external_pool", dt, cam_pos, _bound)


static func _sync_prop(e: Dictionary, spec: Dictionary) -> void:
	var fig: Variant = e.get("fig")
	if fig == null:
		return
	if spec.is_empty():
		if String(e.get("last_hold_sig", "")) != "":
			e["last_hold_sig"] = ""
			fig.call("hold", {})
		return
	KratorSimCrowd._equip_valid_hold(fig, spec, e)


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
