extends SceneTree
## Whether the player walks on the landings of a town as they are drawn, headless, one town a run (under a minute):
##   <godot> --headless --path godot --script res://tests/landing_walk_test.gd -- battered_port
## (or erewhon). Over every quay, dock, stage and ghat the scene's own walker, its CharacterBody3D, is walked by the W key: from
## the shore up on to the deck, over it, down into its low parts, and back to the shore. All the way its feet are measured against
## the town as it is drawn: the dry triangles of the ground, the streets, the masonry and the kit's pieces are put in a space of
## their own, and a body like the player's is let down on them where the player is. The player comes down on it out of flight as
## well, and stands on it in company (the port's party, which moves the player itself). Then such a body is let down all over the
## landing in both spaces, on what is drawn and on what the town collides with, and must come to rest at one height.

const KTownFooting := preload("res://krator/sim/town/ktown_footing.gd")

const HAND := 0.10                  # m: a hand's width: how far feet may be from what is drawn
const NEAR := 0.15                  # m: a point of the way is reached
const PACE := 0.4                   # m: how often on the way the feet are measured
const GRAIN := 0.6                  # m: the lattice of the places a body is let down on
const SLIM := 0.02                  # m: so much slimmer is the body let down than the player's: a wall it brushes is not in its way
const S := NAN                      # a point on the shore or on a stair: as high as that is
const DOOR := true                  # the door there is opened

## the round over each kind of landing, in its lot's frame: [x along it, z out over the water, the height drawn there over the lot's
## own y]. The heights are the kit's own (kits/eternian/src/71-et-harbour.js, kits/xanadu/src/87c-xa-erewhon.js, 88f-xa-harbour.js)
const QUAY := [[5.0, -5.8, 2.25], [5.0, 1.6, 2.25], [-6.0, 1.6, 2.25], [-6.0, -5.8, 2.25], [14.5, -5.8, 2.25], [14.5, 1.6, 2.25],
	[14.5, 5.0, 0.0], [-14.5, 5.0, 0.0], [14.5, 5.0, 0.0], [18.6, 5.0, S], [18.6, -9.0, S]]
const CANAL := [[-3.0, 3.0, 0.0], [-3.0, -0.8, 1.23], [-5.2, -4.8, 1.23], [0.4, -4.8, 1.23], [0.4, -1.5, 1.23], [5.4, -1.5, 1.23],
	[0.4, -1.5, 1.23], [-3.0, -0.8, 1.23], [-3.0, 3.0, 0.0]]
const DOCK := [[-6.0, -11.0, 0.0], [-2.0, -11.0, 0.0], [-2.0, 4.6, 0.0], [-8.0, 4.6, 0.0, DOOR], [-8.0, 1.6, 0.38], [-10.4, -7.0, 0.38],
	[-5.6, -7.0, 0.38], [-8.0, 1.6, 0.38], [-8.0, 4.6, 0.0], [-0.6, 0.0, 0.0], [1.2, 9.2, 0.40], [7.0, 9.6, 0.40], [7.0, 11.5, 0.0], [11.0, 11.5, 0.0],
	[11.0, -11.0, 0.0], [-6.0, -11.0, 0.0]]
const FERRY := [[-0.35, -6.5, 0.0], [-0.35, -0.6, 1.30], [0.0, 6.0, 1.30], [-0.35, -0.6, 1.30], [-0.35, -6.5, 0.0]]
const FISH := [[2.4, -1.0, 0.0], [2.4, -3.2, 0.40], [0.0, -3.6, 0.40], [0.0, 0.0, 1.18], [0.0, 7.2, 1.18], [0.0, 0.0, 1.18], [0.0, -3.6, 0.40],
	[-6.0, -3.2, 0.40], [-2.4, -1.0, 0.0], [-2.4, 6.4, 0.0], [-2.4, -1.0, 0.0], [-6.0, -3.2, 0.40], [2.4, -3.2, 0.40], [2.4, -1.0, 0.0]]
const XA_QUAY := [[4.0, -3.0, 1.18], [4.0, 2.8, 1.10], [-10.8, 2.2, 1.18], [-11.4, -3.0, 1.18], [11.4, -3.0, 1.18], [11.4, 2.4, 1.10],
	[4.0, 2.8, 1.10], [4.0, -3.0, 1.18]]
const HARBOUR_QUAY := [[2.0, 3.5, 0.03], [-15.0, 3.5, 0.03], [15.0, 3.5, 0.03], [8.1, 3.5, 0.03], [8.1, 5.97, -0.30], [11.0, 5.97, S],
	[8.1, 5.97, -0.30], [8.1, 3.5, 0.03], [2.0, 3.5, 0.03]]
const GHAT := [[0.0, 0.0, S], [0.0, 7.6, -2.64], [0.0, 3.0, S], [-6.0, 3.0, S], [5.0, 0.0, S], [0.0, 0.0, S]]
## the governor's forecourt (88k-xa-landing.js): in by the gate, round the pots, up on the portico to the house's door, by the office
const COURT := [[0.0, 12.2, 0.075], [0.0, 8.0, 0.075], [-9.0, 8.0, 0.075], [-9.0, 1.5, 0.075], [-9.0, 5.5, 0.075], [0.0, 5.5, 0.075], [0.0, 1.2, 0.32],
	[-3.0, 0.4, 0.32], [3.0, 0.4, 0.32], [0.0, 1.2, 0.32], [0.0, 5.5, 0.075], [5.5, 6.0, 0.075], [5.5, 10.0, 0.075], [0.0, 10.0, 0.075], [0.0, 12.2, 0.075]]
## from the water before the vault's wharf (cove:16) out at the cave's mouth and up the sea's floor to the beach: the world's x and z
const WADE_OUT := [[-222.0, -4.0], [-212.0, -6.0], [-213.0, -18.0], [-222.0, -24.0], [-227.2, -23.5]]
## a landing -> [the way on to it from the shore, the round over it]; back by the way it came
## (three of the port's have a gangway from the street, laid at its own place on each: extras.shore's quay:gangway_*)
static var WAYS := {
	"battered_port": {
		"cove:0": _quay(6.6), "cove:1": _quay(4.1), "cove:2": _quay(-0.95),
		"cove:3": [[[3.0, -15.5, S], [3.0, -11.0, 0.0]], DOCK], "cove:4": [[[-6.0, -15.5, S]], DOCK],
		"cove:5": [[[9.6, 5.3, S], [7.0, 5.3, 0.0], [-3.0, 5.3, 0.0]], CANAL], "cove:24": [[[-3.0, 9.5, S]], CANAL],
		"cove:7": [[[-0.35, -10.0, S]], FERRY],
		"cove:6": [[[9.6, -1.5, S], [6.2, -1.0, 0.0]], FISH], "cove:26": [[[2.4, 10.5, S], [2.4, 6.4, 0.0]], FISH],
		# the wharf in the sea vault: from the lane on the beach at the vault's mouth, along the walk laid round the shell's end
		"cove:16": [[[26.4, 12.8, S], [21.2, 11.8, S], [15.2, 13.8, S], [10.6, 13.8, S], [7.4, 10.6, S], [7.4, -1.5, S], [5.2, -1.5, 1.23],
			[-3.0, -0.8, 1.23]], CANAL]},
	"erewhon": {
		"er.lot.22": [[[0.0, -8.5, S]], HARBOUR_QUAY], "er.lot.23": [[[4.0, -8.5, S]], XA_QUAY], "er.lot.24": [[[4.0, -8.5, S]], XA_QUAY],
		"er.lot.25": [[[0.0, -9.5, S]], GHAT], "er.lot.26": [[[0.0, -9.5, S]], GHAT],
		"er.lot.35": [[[0.0, 16.0, S]], COURT], "er.lot.divan": [[[0.0, 16.0, S]], COURT],
		"er.lot.16": [[[0.0, -9.5, S]], GHAT]},      # the pilgrims' ghat on its islet
}
const LANDINGS := ["et_quay", "et_dock", "et_canal_landing", "et_fish_landing", "et_ferry_landing", "xa_quay", "xa_harbour_quay", "xa_ghat", "xa_governor"]


## a quay's round, on to it and off by the gangway at `x`
static func _quay(x: float) -> Array:
	return [[[x, -13.0, S], [x, -6.0, 2.25]], QUAY + [[x, -13.0, S], [x, -6.0, 2.25]]]


var fails := 0
var passes := 0
var town := "battered_port"
var scene: Node3D = null
var walker: CharacterBody3D = null
var drawn := Drawn.new()


## the town as it is drawn: its dry triangles round the landings
class Drawn:
	var body := CapsuleShape3D.new()    # who is let down
	var broad := CapsuleShape3D.new()   # and them with a hand's width to spare
	var mesh := TriangleMesh.new()
	var state: PhysicsDirectSpaceState3D = null
	var F := PackedVector3Array()
	var of := PackedInt32Array()        # a triangle -> what it belongs to, in `names`
	var names := PackedStringArray()
	var near: Array[AABB] = []          # where triangles are asked for
	var _held: Array = []

	func add(arrays: Array, xf: Transform3D, box: AABB, name: String) -> void:
		var here := near.filter(func(b: AABB) -> bool: return b.intersects(xf * box))
		if here.is_empty():
			return
		names.append(name)
		var V: PackedVector3Array = xf * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		var I: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array(range(V.size()))
		for t in range(0, I.size() - 2, 3):
			var a := V[I[t]]
			var b := V[I[t + 1]]
			var c := V[I[t + 2]]
			var lo := a.min(b).min(c)
			var hi := a.max(b).max(c)
			for h: AABB in here:
				if lo.x < h.end.x and hi.x > h.position.x and lo.z < h.end.z and hi.z > h.position.z:
					F.append(a)
					F.append(b)
					F.append(c)
					of.append(names.size() - 1)
					break

	func read_nodes(root: Node, but: Array) -> void:
		for n in root.get_children():
			if String(n.name) in but or String(n.name).to_lower().contains("water") or (n is Node3D and not (n as Node3D).visible):
				continue
			read_nodes(n, but)
			var mi := n as MeshInstance3D
			if mi != null and mi.mesh != null:
				for si in mi.mesh.get_surface_count():
					add(mi.mesh.surface_get_arrays(si), mi.global_transform, mi.mesh.get_aabb(), "%s/%s" % [mi.get_parent().name, mi.name])

	## the kit's pieces, from the city's own arrays (a renderer that draws nothing keeps no MultiMesh to read back)
	func read_lots(lots: Array, protos: Dictionary, default_kit: String) -> void:
		for L: Dictionary in lots:
			var pid := "%s:%s#%d" % [L.get("kit", default_kit), L["key"], int(L.get("v", 0))]
			pid = pid if protos.has(pid) else pid.get_slice("#", 0) + "#0"
			if not protos.has(pid) or not near.any(func(b: AABB) -> bool: return b.grow(40.0).has_point(Vector3(L["x"], L["y"], L["z"]))):
				continue
			var xf := Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(L["x"], L["y"], L["z"]))
			for P: Dictionary in protos[pid]["surfaces"]:
				if not str(P.get("fam", "")).to_lower().ends_with("water"):
					var box := AABB(P["arrays"][Mesh.ARRAY_VERTEX][0], Vector3.ZERO)
					for v: Vector3 in P["arrays"][Mesh.ARRAY_VERTEX]:
						box = box.expand(v)
					add(P["arrays"], xf, box, "%s, %s %s" % [L["id"], L["key"], P.get("fam", "")])

	func close(root: Node, like: CapsuleShape3D) -> void:
		body.radius = like.radius - SLIM
		body.height = like.height
		broad.radius = like.radius + HAND * 0.5
		broad.height = like.height
		mesh.create_from_faces(F)
		var stone := ConcavePolygonShape3D.new()
		stone.backface_collision = true
		stone.set_faces(F)
		var space := PhysicsServer3D.space_create()
		PhysicsServer3D.space_set_active(space, true)
		var it := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		cs.shape = stone
		it.add_child(cs)
		root.add_child(it)
		PhysicsServer3D.body_set_space(it.get_rid(), space)
		state = PhysicsServer3D.space_get_direct_state(space)
		_held = [it, space]

	func free_space() -> void:
		(_held[0] as Node).free()
		PhysicsServer3D.free_rid(_held[1])

	## where the feet of a body come to rest that is let down `far` from `up` over a point. NAN: it has no room there, -INF: it falls on.
	## (Let down a hand at a time and then by halves, asked each time if it touches: the engine's own cast misses a face now and then)
	func rest(on: PhysicsDirectSpaceState3D, p: Vector3, up: float, far: float, but: Array[RID] = []) -> float:
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = body
		q.exclude = but
		var touches := func(y: float) -> bool:
			q.transform.origin = Vector3(p.x, y + body.height * 0.5, p.z)
			return not on.intersect_shape(q, 1).is_empty()
		var free := p.y + up
		if touches.call(free) or (on == state and inside(q.transform.origin)):
			return NAN
		var step := HAND
		for n in ceili(far / HAND):
			if touches.call(free - step):
				while step > 0.001:
					step *= 0.5
					free -= 0.0 if touches.call(free - step) else step
				return free
			free -= step
		return -INF

	## how high they stand at a point: let down from a hand over it, or from as far up as it takes to have room. INF: there is none
	func stand(on: PhysicsDirectSpaceState3D, p: Vector3, but: Array[RID] = []) -> float:
		for up in range(1, 60, 3):
			var y := rest(on, p, up * HAND, 60.0 if up == 1 else 0.4, but)
			if not is_nan(y):
				return y
		return INF

	## the ground, or a street or lane, which is drawn up to a hand and a half over it: the town's to answer for, not the landing's
	static func land(what: String) -> bool:
		return what.begins_with("TerrainRoot") or what in ["TownRoot/Streets", "TownRoot/Lanes"]

	## has a body whose feet are at a point a hand's width to spare there (a kit's solids are collided to within half of one), and no
	## land lies against it
	func roomy(p: Vector3) -> bool:
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = broad
		q.transform.origin = p + Vector3.UP * (HAND * 1.5 + broad.height * 0.5)
		if not state.intersect_shape(q, 1).is_empty():
			return false
		for by: Vector3 in [Vector3.ZERO, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
			for h: Array in along(p + by * broad.radius + Vector3.UP * 1.5, Vector3.DOWN, 6):
				if land(h[2]):
					if h[0].y > p.y - HAND * 0.5:
						return false
					break
		return true

	## the faces on a line from a point, from the nearest on: [where, does the line go out of something there, what it is]
	func along(p: Vector3, way: Vector3, most := 40) -> Array:
		var got: Array = []
		while got.size() < most:
			var h := mesh.intersect_ray(p, way)
			if h.is_empty():
				break
			var i := int(h["face_index"]) * 3
			got.append([h["position"], (F[i + 2] - F[i]).cross(F[i + 1] - F[i]).dot(way) > 0.0, names[of[i / 3]]])     # (a front face is wound clockwise)
			p = (h["position"] as Vector3) + way * 0.001
		return got

	## is a point in the stone or under the ground. The kit's pieces and the masonry are closed solids: from inside one the first face
	## of any is seen from behind, to most sides
	func inside(p: Vector3) -> bool:
		for h: Array in along(p + Vector3(0.0013, 0.0, 0.0017), Vector3.UP):
			if str(h[2]).ends_with("VaultShell"):
				break                           # (in the cave, not in the hill over it)
			if h[1] and str(h[2]).begins_with("TerrainRoot"):
				return true
		var sides := 0
		for k in 5:
			for h: Array in along(p, Vector3.RIGHT.rotated(Vector3.UP, 0.1 + k * TAU / 5.0), 4):
				if str(h[2]).contains(", ") or str(h[2]).begins_with("Masonry"):
					sides += 1 if h[1] else 0
					break
		return sides >= 3

	## how far feet are over what is drawn there (below 0: in it), and what that is ("": nothing to stand on is drawn)
	func off(feet: Vector3) -> Array:
		var y := stand(state, feet)
		var on := along(Vector3(feet.x + 0.0013, y + 0.05, feet.z + 0.0017), Vector3.DOWN, 1) if is_finite(y) else []
		return [feet.y - y, str(on[0][2]) if on else ""]


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if WAYS.has(a):
			town = a
	scene = (load("res://%s.tscn" % town) as PackedScene).instantiate()
	scene.set("enable_crowd", false)
	scene.set("_cli_no_sim", true)          # (the port can do without its sim and its plants)
	scene.set("_cli_no_flora", true)
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	scene.set_physics_process(false)
	scene.set("walk_mode", true)
	walker = scene.get("walker")
	var T: RefCounted = scene.get("town")
	var lots: Array = T.call("_plan_lots")
	var landings: Array = lots.filter(func(L: Dictionary) -> bool: return str(L["key"]) in LANDINGS)
	var left: Array = landings.filter(func(L: Dictionary) -> bool: return not WAYS[town].has(str(L["id"]))).map(func(L: Dictionary) -> String: return "%s %s" % [L["id"], L["key"]])
	ok("there is a way to walk for every landing of the town", left.is_empty() and landings.size() == WAYS[town].size(), "%d landings%s" % [landings.size(), "; none for " + ", ".join(left) if left else ""])
	for L: Dictionary in landings:
		var box := AABB(_at(L, [0.0, 0.0]), Vector3.ZERO)
		for p: Array in _way(L):
			box = box.expand(_at(L, p))
		drawn.near.append(box.grow(8.0))
	# (VaultHood is the outer face of the sea vault's one sheet of rock, VaultShell its inner: a ceiling, not stone round anybody)
	drawn.read_nodes(scene.get("world_root"), ["Buildings", "FloraRoot", "PeopleRoot", "VaultHood"])
	drawn.read_lots(lots, T.get("city").get("protos"), str(T.get("default_kit")))
	drawn.close(root, (walker.find_children("*", "CollisionShape3D", true, false)[0] as CollisionShape3D).shape)
	print("%s: %d triangles drawn round %d landings" % [town, drawn.of.size(), landings.size()])
	for i in 3:
		await physics_frame
	for L: Dictionary in landings:
		_walk_over(L)
		_come_down(L)
		_everywhere(L, lots)
	for L: Dictionary in landings.filter(func(l: Dictionary) -> bool: return str(l["id"]) == "cove:16"):
		_fall(L)
	_control()
	if town == "battered_port":
		_in_company(landings)
	drawn.free_space()
	print("landing_walk_test %s: %d passed, %d failed" % [town, passes, fails])
	quit(1 if fails > 0 else 0)


## from the shore, over the landing and back
func _way(L: Dictionary) -> Array:
	var on: Array = WAYS[town][L["id"]][0]
	var back := on.duplicate()
	back.reverse()
	return on + WAYS[town][L["id"]][1] + back


## a point of a lot's frame in the world
func _at(L: Dictionary, p: Array) -> Vector3:
	var y: float = p[2] if p.size() > 2 and not is_nan(p[2]) else 0.0
	return Vector3(L["x"], L["y"], L["z"]) + Vector3(p[0], y, p[1]).rotated(Vector3.UP, float(L.get("ry", 0.0)))


## a point of the world in a lot's frame, as it is said
func _in(L: Dictionary, p: Vector3) -> String:
	var q := (p - Vector3(L["x"], L["y"], L["z"])).rotated(Vector3.UP, -float(L.get("ry", 0.0)))
	return "x %.1f z %.1f" % [q.x, q.z]


func _key(down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_W
	e.physical_keycode = KEY_W
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _step() -> void:
	scene.call("_physics_process", 1.0 / 60.0)


## the W key held until the player is at a point of the world, or has had half as long again as it takes: whether they are there. Where
## they were on the way is told
func _go(to: Vector3, told: Array) -> bool:
	var been := walker.global_position
	var left := int(_level(to) / 6.0 * 60.0 * 1.5) + 60
	_key(true)
	while left > 0 and _level(to) > NEAR:
		scene.set("yaw", atan2(walker.global_position.x - to.x, walker.global_position.z - to.z))
		_step()
		left -= 1
		if walker.is_on_floor() and walker.global_position.distance_to(been) > PACE:
			been = walker.global_position
			told.append(been)
	_key(false)
	return _level(to) <= NEAR


## how far the player is from a point, on the level
func _level(to: Vector3) -> float:
	return Vector2(to.x - walker.global_position.x, to.z - walker.global_position.z).length()


## the player walked along the way. One who does not get to a point of it is told, set down there and goes on
func _walk_over(L: Dictionary) -> void:
	var way := _way(L)
	var missed := PackedStringArray()
	var told: Array = []
	for i in way.size():
		var to := _at(L, way[i])
		var there := i > 0 and _go(to, told)
		if i > 0 and not there:
			missed.append("stops at %s %.2f, on the way to %s" % [_in(L, walker.global_position), walker.global_position.y - float(L["y"]), _in(L, to)])
		if way[i].size() > 3:
			scene.call("toggle_nearest_door")
			for city: Node in scene.call("_active_city_roots"):
				for k in 40:
					KratorKitDoors.tick(city.get_meta("door_rig"), 0.05)
		if not there:
			scene.call("_place_walker", to.x, to.z)
			if not is_nan(way[i][2]):
				walker.global_position = to + Vector3.UP * 0.05
		for k in 40:
			_step()
		told.append(walker.global_position)
		var high := walker.global_position.y - float(L["y"])
		if not is_nan(way[i][2]) and absf(high - float(way[i][2])) > HAND:
			missed.append("%s at %s, not %.2f" % ["%.2f" % high, _in(L, to), way[i][2]])
	var who := "%s %s" % [L["id"], L["key"]]
	ok("%s: the player gets from the shore up on the deck, over it and back" % who, missed.is_empty(), "; ".join(missed.slice(0, 4)) + (" and %d more" % (missed.size() - 4) if missed.size() > 4 else ""))
	told = told.map(func(p: Vector3) -> Array: return [p] + drawn.off(p)).filter(func(r: Array) -> bool: return not Drawn.land(r[2]))
	_say("%s: and has their feet on what is drawn all over it" % who, L, told)


## the player out of flight (F: the scene sets the walker down under the camera) at the points of the round
func _come_down(L: Dictionary) -> void:
	_at_the_points(L, "and who comes down on it out of flight stands on it", func(to: Vector3) -> Vector3:
		scene.call("_place_walker", to.x, to.z)
		for k in 40:
			_step()
		return walker.global_position)


## the player with a companion, as in the port's two ventures: it is the party that moves their body then, and no collider stops or
## bears it. (Of the town's sim only what knows the floors is here: the whole of it is longer in the making than all the rest)
func _in_company(landings: Array) -> void:
	var layer: Node3D = (load("res://battered_port/bp_sim_layer.gd") as Script).new()
	layer.set("town", scene.get("town"))
	layer.set("footing", KTownFooting.new(scene.get("town"), scene.get("ground")))
	scene.set("sim", layer)
	scene.call("_make_party", "")
	var me: Node3D = (scene.get("party") as Node3D).call("leader")
	for L: Dictionary in landings:
		_at_the_points(L, "and who has company there stands on it", func(to: Vector3) -> Vector3:
			me.call("place", to)
			_step()
			return me.call("feet"))
	scene.set("sim", null)
	layer.free()


## where the player's feet are when they are brought to the points of the round whose height is known
func _at_the_points(L: Dictionary, what: String, bring: Callable) -> void:
	var missed := PackedStringArray()
	var on: Array = WAYS[town][L["id"]][1].filter(func(p: Array) -> bool: return not is_nan(p[2]))
	for p: Array in on:
		var to := _at(L, p)
		var feet: Vector3 = bring.call(to)
		if absf(feet.y - to.y) > HAND or feet.distance_to(to) > 2.0 * NEAR:
			missed.append("%.2f at %s, not %.2f at %s" % [feet.y - float(L["y"]), _in(L, feet), p[2], _in(L, to)])
	ok("%s %s: %s" % [L["id"], L["key"], what], missed.is_empty() and not on.is_empty(), "%d of %d places wrong%s" % [missed.size(), on.size(), "; " + "; ".join(missed.slice(0, 3)) if missed else ""])


## a body let down wherever the landing is drawn with room over it, on what is drawn and on what the town collides with. (Not where a
## house of the town stands over it: that is one box, wider than its walls here and there; nor where the hillside does: one walks on
## that. And a door is in nobody's way for good)
func _everywhere(L: Dictionary, lots: Array) -> void:
	var b := Vector2(float(L.get("fw", L["w"])), float(L.get("fd", L["d"]))) * 0.5
	var a := -b
	for p: Array in _way(L):
		a = a.min(Vector2(p[0], p[1]))
		b = b.max(Vector2(p[0], p[1]))
	var town_state := scene.get_world_3d().direct_space_state
	var but: Array[RID] = [walker.get_rid()]
	for city: Node in scene.call("_active_city_roots"):
		for n: CollisionObject3D in city.find_children("*", "CollisionObject3D", true, false):
			but.append(n.get_rid())
	var told: Array = []
	for i in int((b.x - a.x) / GRAIN) + 1:
		for j in int((b.y - a.y) / GRAIN) + 1:
			var p := _at(L, [a.x + i * GRAIN, a.y + j * GRAIN])
			if lots.any(func(l: Dictionary) -> bool: return not str(l["key"]) in LANDINGS and _over(l, p)):
				continue
			for h: Array in drawn.along(p + Vector3.DOWN * 8.0, Vector3.UP):
				p.y = h[0].y
				if p.y > float(L["y"]) + 2.6:
					break
				if h[1] and (str(h[2]).begins_with(str(L["id"]) + ",") or str(h[2]).begins_with("Masonry")):
					var y := drawn.rest(drawn.state, p, 0.3, 0.6)
					if is_finite(y) and drawn.roomy(Vector3(p.x, y, p.z)):
						told.append([p, drawn.stand(town_state, p, but) - y, str(h[2])])
	_say("%s %s: and it bears a body everywhere as it is drawn" % [L["id"], L["key"]], L, told)


## is a point in a lot's footprint, or a body's width from it
func _over(L: Dictionary, p: Vector3) -> bool:
	var q := (p - Vector3(L["x"], L["y"], L["z"])).rotated(Vector3.UP, -float(L.get("ry", 0.0)))
	return absf(q.x) < float(L.get("fw", L["w"])) * 0.5 + 0.4 and absf(q.z) < float(L.get("fd", L["d"])) * 0.5 + 0.4


## what is said of feet measured: [[where, how far off, what of], ...]
func _say(what: String, L: Dictionary, told: Array) -> void:
	var bad: Array = told.filter(func(r: Array) -> bool: return not absf(r[1]) <= HAND)
	bad.sort_custom(func(a: Array, b: Array) -> bool: return absf(a[1]) > absf(b[1]))
	var worst := "; the worst: " + "; ".join(bad.slice(0, 3).map(func(r: Array) -> String: return "%+.2f m at %s, %s" % [r[1], _in(L, r[0]), "on " + r[2] if r[2] else "where nothing to stand on is drawn"])) if bad else ""
	ok(what, bad.is_empty() and told.size() > 4, "%d of %d places off%s" % [bad.size(), told.size(), worst])


## the water before the wharf in the sea vault is over the cave's bed: who falls in stands on that, is not lost under the world, and
## walks out over the sea's floor to the beach by the mouth
func _fall(L: Dictionary) -> void:
	walker.global_position = _at(L, [0.0, 9.0, 1.0])
	walker.velocity = Vector3.ZERO
	for k in 240:
		_step()
	var bed := float(scene.get("town").get("vault")["floorY"])
	ok("cove:16: who falls off the wharf comes to stand on the cave's bed", walker.is_on_floor() and walker.global_position.y > bed - 1.5, "at %.1f m, its floor laid at %.1f m" % [walker.global_position.y, bed])
	var out := WADE_OUT.all(func(p: Array) -> bool: return _go(Vector3(p[0], 0.0, p[1]), []))
	ok("cove:16: and walks out of the cave to the beach", out and walker.global_position.y > -0.5, "at %.1f m, x %.1f z %.1f" % [walker.global_position.y, walker.global_position.x, walker.global_position.z])


## a measure that calls everything right is no check: feet on a deck are, a step lower or higher they are not
func _control() -> void:
	var L: Dictionary = (scene.get("town").call("_plan_lots") as Array).filter(func(l: Dictionary) -> bool: return str(l["key"]) in ["et_quay", "xa_quay"])[0]
	var p := _at(L, [4.0, -3.0, 2.25 if town == "battered_port" else 1.18])
	var on := drawn.off(p)
	var low := drawn.off(p - Vector3.UP * 0.4)
	var deep := drawn.off(p - Vector3.UP * 2.2)
	var high := drawn.off(p + Vector3.UP * 0.4)
	ok("the measure tells feet on a deck from feet in it and over it", absf(on[0]) < 0.02 and absf(low[0] + 0.4) < 0.02 and absf(deep[0] + 2.2) < 0.02 and absf(high[0] - 0.4) < 0.02,
		"%+.2f, %+.2f, %+.2f, %+.2f m on %s" % [on[0], low[0], deep[0], high[0], on[1]])
