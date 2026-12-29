extends SceneTree
## Whether the people of a town who stand out of doors stand on what is drawn under them, headless:
##   <godot> --headless --path godot --script res://tests/character/town_footing_test.gd -- battered_port
## (or erewhon). The town is looked at as it opens and then taken through a day by the half hour. Wherever somebody stands out of
## doors the viewer is put near them, so that the town gives them a body, and where the crowd would set that body's feet is
## measured against the town's own meshes, triangle by triangle: its ground, streets, water and masonry as built, and its kit
## pieces where its lots stand.
## Feet are on a surface that is no more than HAND from them. Somebody with a surface across the body, or with stone or water all
## round them, stands IN it (a deck, a lake), somebody with none at the feet stands OVER the next one down; both are off, and all
## who are off are named. Who is on the way is measured the same every three hours, against a share: some ways themselves run
## through a wall or over open water, where no height is right.
## Nobody is drawn, so it needs no character pieces: a crowd with no bodies in it takes the crowd's place, and seats them by the
## crowd's own rule.

const Crowd := preload("res://krator/sim_crowd.gd")
const KMover := preload("res://krator/kmover.gd")
const Footing := preload("res://krator/sim/town/ktown_footing.gd")
const TOWNS := ["battered_port", "erewhon"]
const HAND := 0.10                          # m: a hand's width
const TALL := 1.6                           # m: a surface no more than this over the feet goes through the body
const LOOK := 100.0                         # m: whoever stands in one such square is looked at from its middle (its corners are
                                            # nearer than a sim gives bodies: 75 m, 80 m)
const FAR := Vector3(1e6, 0.0, 1e6)
## the bodies there are for each of a sim's groups: more than it draws in play, so that nobody near the viewer goes without one (nine
## hundred of the port's meet at its market hall at seven in the morning)
const POOL := {"town": 1000, "guard": 300, "raider": 40}
## the share of the steps of those on their way that may be off: none of the port's, whose ways are looked up round what stands
## between (battered_port/bp_legs.gd); Erewhon's avenue runs through the golden way's stair (0.2 in a hundred). It may only fall
const ASTRAY := {"battered_port": 0.0, "erewhon": 0.005}
## the heroes of a town, who stand in it but not in its crowd
const HEROES := {"battered_port": "res://battered_port/bp_heroes.gd"}

var fails := 0
var passes := 0
var town := "battered_port"
var scene: Node3D = null
var sim: Node3D = null
var crowd: Feet = null
var by_id := {}                             # a citizen's id -> them
var stood := {}                             # "id x z" -> {who, act, place, hour, feet}: everybody who stood somewhere out of doors
var walked := {}                            # the same of those who were on their way
var missed := 0                             # who stood out of doors and was given no body
var opening := true                         # is it still the moment the town opens
var drawn := Drawn.new()


## the crowd with nobody in it: it keeps where each body's feet would be set, by step_external_pool's own rule
class Feet extends Crowd:
	func _ready() -> void:
		external_sim_driven = true

	func _process(_dt: float) -> void:
		pass

	func step_external_pool(_dt: float, _cam: Vector3, bound: Dictionary) -> void:
		for i: int in bound:
			var at: Vector3 = npcs[i]["world_pos"]
			if not bool(npcs[i].get("exact_y", false)):
				at.y = _resolve_elevation(at, false, at.y)
			npcs[i]["feet"] = at


## what is drawn over and under the points asked about: ask for them all with want(), read the town in once, then at()
class Drawn:
	var cells := {}                         # Vector2i metre -> PackedVector2Array of the points asked about in it
	var hits := {}                          # Vector2 point -> [[y, 1 facing up or -1 down, is it water, what it is, its piece], ...]
	var tris := 0
	var _in := {}                           # [piece, point in it] -> is that in its stone

	func want(p: Vector2) -> void:
		if hits.has(p):
			return
		hits[p] = []
		var k := Vector2i(p.floor())
		if not cells.has(k):
			cells[k] = PackedVector2Array()
		cells[k].append(p)

	func at(p: Vector2) -> Array:
		var h: Array = hits[p]
		h.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		return h

	## the points of `from` inside a box
	static func _within(from: Dictionary, box: AABB) -> Dictionary:
		var out := {}
		var a := Vector2i(floori(box.position.x), floori(box.position.z))
		var b := Vector2i(floori(box.end.x), floori(box.end.z))
		for k: Vector2i in from:
			if k.x >= a.x and k.y >= a.y and k.x <= b.x and k.y <= b.y:
				out[k] = from[k]
		return out

	## one surface's triangles against the points: `found` is told (point, y, facing)
	func _scan(arrays: Array, xf: Transform3D, pts: Dictionary, found: Callable) -> void:
		var V: PackedVector3Array = xf * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		var I := PackedInt32Array()
		if arrays[Mesh.ARRAY_INDEX] is PackedInt32Array:
			I = arrays[Mesh.ARRAY_INDEX]
		else:
			I = PackedInt32Array(range(V.size()))
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for k: Vector2i in pts:
			lo = lo.min(Vector2(k))
			hi = hi.max(Vector2(k + Vector2i.ONE))
		for t in range(0, I.size() - 2, 3):
			var a := V[I[t]]
			var b := V[I[t + 1]]
			var c := V[I[t + 2]]
			var x0 := minf(a.x, minf(b.x, c.x))
			var x1 := maxf(a.x, maxf(b.x, c.x))
			var z0 := minf(a.z, minf(b.z, c.z))
			var z1 := maxf(a.z, maxf(b.z, c.z))
			if x1 < lo.x or x0 > hi.x or z1 < lo.y or z0 > hi.y:
				continue
			var twice := (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)      # (twice its area from above; none: a wall)
			if absf(twice) < 1e-7:
				continue
			tris += 1
			for i in range(floori(x0), floori(x1) + 1):
				for j in range(floori(z0), floori(z1) + 1):
					if not pts.has(Vector2i(i, j)):
						continue
					for p: Vector2 in pts[Vector2i(i, j)]:
						var u := ((b.z - c.z) * (p.x - c.x) + (c.x - b.x) * (p.y - c.z)) / twice
						var v := ((c.z - a.z) * (p.x - c.x) + (a.x - c.x) * (p.y - c.z)) / twice
						if u >= -1e-5 and v >= -1e-5 and u + v <= 1.00001:
							# (a front face is wound clockwise, seen from the side it faces)
							found.call(p, u * a.y + v * b.y + (1.0 - u - v) * c.y, 1 if (b - a).cross(c - a).y < 0.0 else -1)

	## every mesh drawn under `root`, less the subtrees named in `but`
	func read_nodes(root: Node, but: Array) -> void:
		var open: Array = [root]
		while not open.is_empty():
			var n: Node = open.pop_back()
			if String(n.name) in but or (n is Node3D and not (n as Node3D).visible):
				continue
			open.append_array(n.get_children())
			var mi := n as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var pts := _within(cells, mi.global_transform * mi.mesh.get_aabb())
			if pts.is_empty():
				continue
			var what := "%s/%s" % [mi.get_parent().name, mi.name]
			var wet := String(mi.name).to_lower().contains("water") or String(mi.get_parent().name) == "WaterRoot"
			for si in mi.mesh.get_surface_count():
				_scan(mi.mesh.surface_get_arrays(si), mi.global_transform, pts, func(p: Vector2, y: float, up: int) -> void:
					hits[p].append([y, up, wet, what]))

	## the kit pieces, from the city's own arrays: a renderer that draws nothing keeps no MultiMesh to read back
	func read_lots(lots: Array, protos: Dictionary, default_kit: String) -> void:
		var stands := {}                    # piece -> [[lot, its points: local point -> world point], ...]
		for L: Dictionary in lots:
			var pid := "%s:%s#%d" % [L.get("kit", default_kit), L["key"], int(L.get("v", 0))]
			if not protos.has(pid):
				pid = pid.get_slice("#", 0) + "#0"
			if not protos.has(pid):
				continue
			var xf := Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(L["x"], L["y"], L["z"]))
			var box := AABB()
			for S: Dictionary in protos[pid]["surfaces"]:
				if not S.has("box"):
					S["box"] = _box_of(S["arrays"][Mesh.ARRAY_VERTEX])
				box = S["box"] if box.size == Vector3.ZERO else box.merge(S["box"])
			var pts := _within(cells, xf * box)
			if not pts.is_empty():
				stands.get_or_add(pid, []).append([L, xf, pts])
		for pid: String in stands:
			var local := {}
			var of := {}                    # local point -> [[world point, the lot's y, lot id], ...]
			for s: Array in stands[pid]:
				var back: Transform3D = (s[1] as Transform3D).affine_inverse()
				for k: Vector2i in s[2]:
					for p: Vector2 in s[2][k]:
						var q3 := back * Vector3(p.x, 0.0, p.y)
						var q := Vector2(q3.x, q3.z)
						if not local.has(Vector2i(q.floor())):
							local[Vector2i(q.floor())] = PackedVector2Array()
						local[Vector2i(q.floor())].append(q)
						of.get_or_add(q, []).append([p, float(s[0]["y"]), str(s[0]["id"])])
			for S: Dictionary in protos[pid]["surfaces"]:
				var fam := str(S.get("fam", ""))
				var wet := fam.to_lower().ends_with("water")
				_scan(S["arrays"], Transform3D.IDENTITY, local, func(q: Vector2, y: float, up: int) -> void:
					for o: Array in of[q]:
						hits[o[0]].append([y + o[1], up, wet, "%s %s of %s" % [pid.get_slice(":", 1).get_slice("#", 0), fam, o[2]], [pid, protos[pid]["surfaces"], q, o[1]]]))

	## is there stone of a piece all round a point at this height: the winding number of its triangles, 1 inside a solid and next
	## to 0 outside (a half does, for a solid with a face left out)
	func inside(piece: Array, y: float) -> bool:
		var at := Vector3(piece[2].x, y - float(piece[3]), piece[2].y)
		var key := [piece[0], at]
		if not _in.has(key):
			var turn := 0.0
			for S: Dictionary in piece[1]:
				if str(S.get("fam", "")).to_lower().ends_with("water"):
					continue
				var V: PackedVector3Array = Transform3D(Basis.IDENTITY, -at) * (S["arrays"][Mesh.ARRAY_VERTEX] as PackedVector3Array)
				var I: PackedInt32Array = S["arrays"][Mesh.ARRAY_INDEX] if S["arrays"][Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array(range(V.size()))
				for t in range(0, I.size() - 2, 3):
					var a := V[I[t]]
					var b := V[I[t + 1]]
					var c := V[I[t + 2]]
					var la := a.length()
					var lb := b.length()
					var lc := c.length()
					turn -= 2.0 * atan2(a.dot(b.cross(c)), la * lb * lc + a.dot(b) * lc + b.dot(c) * la + c.dot(a) * lb)
			_in[key] = turn > TAU
		return _in[key]

	static func _box_of(V: PackedVector3Array) -> AABB:
		var b := AABB(V[0], Vector3.ZERO)
		for v in V:
			b = b.expand(v)
		return b


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if TOWNS.has(a):
			town = a
	scene = (load("res://%s.tscn" % town) as PackedScene).instantiate()
	scene.set("enable_crowd", false)
	root.add_child(scene)
	while scene.get("sim") == null:
		await process_frame
	await process_frame
	scene.set_process(false)
	scene.set_physics_process(false)
	sim = scene.get("sim")
	_give_it_feet()
	_a_day()
	for r: Dictionary in stood.values() + walked.values():
		drawn.want(_at(r["feet"]))
	_control(true)
	var T: RefCounted = scene.get("town")
	# (VaultHood is the outer face of the sea vault's one sheet of rock, VaultShell its inner: a ceiling, not stone round anybody)
	drawn.read_nodes(scene.get("world_root"), ["Buildings", "FloraRoot", "PeopleRoot", "VaultHood"])
	drawn.read_lots(T.call("_plan_lots"), T.get("city").get("protos"), str(T.get("default_kit")))
	print("%s: %d people, %d places they stood out of doors in a day, %d steps of those on their way; %d triangles over and under them" % [town, by_id.size(), stood.size(), walked.size(), drawn.tris])
	_control(false)
	_judge()
	print("town_footing_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## the crowd's place taken by one with bodies enough for everybody near
func _give_it_feet() -> void:
	crowd = Feet.new()
	crowd.mode = "esper" if town == "battered_port" else town
	crowd.ground_fn = Callable(scene, "height_at")
	scene.get("people_root").add_child(crowd)
	sim.set("crowd", crowd)
	sim.call("_configure_pool")
	var groups := {}
	var pool: Dictionary = POOL
	if sim.has_method("dress_of"):              # (its bodies go by whose clothes they are in)
		pool = {}
		for c: Dictionary in sim.get("citizens"):
			pool[sim.call("dress_of", c)] = 60
	for g: String in pool:
		for i in int(pool[g]):
			groups[crowd.npcs.size()] = g
			crowd.npcs.append({"id": "%s_%d" % [g, i], "world_pos": Vector3.ZERO, "moving": false, "doing": {}, "yaw": 0.0})
	sim.set("_pool_groups", groups)
	for c: Dictionary in sim.get("citizens"):
		by_id[str(c["id"])] = c


static func _key(id: String, at: Vector2) -> String:
	return "%s %.2f %.2f" % [id, at.x, at.y]


func _a_day() -> void:
	var day := floorf(float(sim.get("clock_min")) / 1440.0) + 1.0
	var heroes: Node3D = (load(HEROES[town]) as GDScript).new() if HEROES.has(town) else null
	if heroes != null:
		heroes.set("host", scene)
		heroes.set("sim", sim)
	var opens := float(sim.get("clock_min")) / 60.0
	_look_round(floorf(opens / 24.0), fmod(opens, 24.0), false)
	opening = false
	for k in 48:
		var hour := k * 0.5
		for c: Dictionary in by_id.values():
			KMover.warp(c, "test")                 # (half an hour gone at once is nobody's walk: the mover would bring them on in a straight line)
		sim.call("tick_frame", 0.0, day, hour, FAR)
		_look_round(day, hour, k % 6 == 0)
		if heroes != null:
			_look_at_heroes(heroes, hour)
	if heroes != null:
		heroes.free()


## are they on their way? As the town opens nobody is yet: they stand where they will set out from (a picture of the town taken
## then shows them there)
func _walks(c: Dictionary) -> bool:
	return not opening and bool(sim.call("citizen_pos", c)["moving"])


## is this somebody out of doors whom nobody has looked at where they are now; `ways`: those on their way too
func _unseen(c: Dictionary, ways: bool) -> bool:
	var at: Dictionary = sim.call("citizen_pos", c)
	if not bool(at["outdoor"]) or c.has("hero") or (_walks(c) and not ways):
		return false
	return not (walked if _walks(c) else stood).has(_key(c["id"], at["pos"]))


## the viewer taken round to them all
func _look_round(day: float, hour: float, ways: bool) -> void:
	var squares := {}
	for c: Dictionary in by_id.values():
		if _unseen(c, ways):
			squares[Vector2i(((sim.call("citizen_pos", c)["pos"] as Vector2) / LOOK).floor())] = true
	for q: Vector2i in squares:
		_look(day, hour, (Vector2(q) + Vector2(0.5, 0.5)) * LOOK)
	for c: Dictionary in by_id.values():        # (a town may draw no more than so many at once: the rest from where they are)
		if _unseen(c, ways):
			_look(day, hour, sim.call("citizen_pos", c)["pos"])
	missed += by_id.values().filter(func(c: Dictionary) -> bool: return _unseen(c, ways)).size()


## the viewer put here, and the feet of everybody who is given a body
func _look(day: float, hour: float, eye: Vector2) -> void:
	sim.call("tick_frame", 3.0, day, hour, Vector3(eye.x, 0.0, eye.y))
	var slots: Dictionary = sim.get("_slot_to_cit")
	for i: int in slots:
		var e: Dictionary = crowd.npcs[i]
		var id := str(slots[i])
		var c: Dictionary = by_id.get(id, {})
		var feet: Vector3 = e["feet"]
		var row := {"who": str(c.get("name", id)), "act": str(c.get("act", "CAMP")), "place": str(c.get("place", "the band's camp")), "hour": hour, "feet": feet}
		(walked if c and _walks(c) else stood)[_key(id, Vector2(feet.x, feet.z))] = row


func _look_at_heroes(heroes: Node3D, hour: float) -> void:
	for hero: String in ["rigo", "kamal"]:
		var at: Dictionary = heroes.call("post", hero)
		var c: Dictionary = {} if hero == "kamal" else (sim.get("citizens") as Array)[int(sim.call("hero_index", hero))]
		if not bool(at["shown"]) or (c and bool(sim.call("citizen_pos", c)["moving"])):
			continue
		var p: Vector2 = at["pos"]
		stood[_key(hero, p)] = {"who": "the hero %s" % hero, "act": str(c.get("act", "POST")), "place": str(c.get("place", "the vault's wharf")), "hour": hour,
			"feet": Vector3(p.x, float(heroes.call("_y_at", p, at)), p.y)}


## where what is drawn at somebody's feet is read: 2 mm off, as the sim's own helper reads it (at the edge of a step the two would
## otherwise differ by the step)
func _at(feet: Vector3) -> Vector2:
	return Vector2(feet.x, feet.z) + Footing.HAIR


## how far these feet are from what is drawn: [metres over it (sunk in it: below 0), what it is, are they off]
func _off(feet: Vector3) -> Array:
	var on: Array = []
	var under: Array = []
	var across: Array = []
	for h: Array in drawn.at(_at(feet)):
		var d: float = h[0] - feet.y
		if d > TALL:
			# (what is over the head: a water, a ground or a street that faces up is all round them, one that faces down is a
			# ceiling; a piece has its stone round them or it has not: an eave, a room)
			if h.size() < 5 and h[1] < 0 or not across.is_empty():
				break
			if h.size() < 5 or drawn.inside(h[4], feet.y + 1.0):
				across = h
		elif d > HAND:
			across = h                      # (the highest there is, water or not)
		elif h[1] > 0 and d < -HAND:
			under = h
		elif h[1] > 0 and not h[2]:
			on = h
	if not across.is_empty():
		return [feet.y - across[0], "in " + across[3], true]
	if not on.is_empty():
		return [feet.y - on[0], on[3], false]
	if not under.is_empty():
		return [feet.y - under[0], "over " + under[3], true]
	return [INF, "with nothing under them", true]


## a measure that calls everything right is no check: under the first deck that stands well over its ground, the bare ground must
## be off and the deck itself must not
var _deck := Vector2.ZERO
func _control(ask: bool) -> void:
	if ask:
		var L: Dictionary = (scene.get("town").call("_plan_lots") as Array).filter(func(l: Dictionary) -> bool: return str(l["key"]) in ["et_canal_landing", "xa_quay"])[0]
		var back := Vector2(0.0, -2.2).rotated(-float(L.get("ry", 0.0)))
		_deck = Vector2(float(L["x"]), float(L["z"])) + back
		drawn.want(_at(Vector3(_deck.x, 0.0, _deck.y)))
		return
	var ground := float(scene.get("ground").call("height_at", _deck.x, _deck.y))
	var top := ground
	for h: Array in drawn.at(_at(Vector3(_deck.x, 0.0, _deck.y))):
		if h[1] > 0 and not h[2] and h[0] < ground + 6.0:
			top = maxf(top, h[0])
	var low := _off(Vector3(_deck.x, ground, _deck.y))
	var high := _off(Vector3(_deck.x, top, _deck.y))
	ok("feet on the bare ground under a deck are called off, feet on the deck are not", bool(low[2]) and not bool(high[2]), "%.2f m %s; %.2f m %s" % [low[0], low[1], high[0], high[1]])


func _judge() -> void:
	ok("everybody who stands out of doors was looked at", missed == 0, "%d not" % missed)
	for set_v: Array in [[stood, 0.0, "everybody who stands out of doors stands on what is drawn there"],
			[walked, float(ASTRAY[town]), "those on their way walk on what is drawn there"]]:
		var rows: Dictionary = set_v[0]
		var bad := {}                       # place -> [what is said of each who is off]
		var n := 0
		var worst := 0.0
		for r: Dictionary in rows.values():
			var o := _off(r["feet"])
			if not bool(o[2]):
				continue
			n += 1
			worst = maxf(worst, absf(o[0]))
			bad.get_or_add(r["place"], []).append("%s (%s, %04.1f h, at %.2f %.2f) %+.2f m %s" % [r["who"], r["act"], r["hour"], r["feet"].x, r["feet"].z, o[0], o[1]])
		for id: String in bad:
			print("  %s %s, %d off: %s" % [id, str((sim.get("places").get(id, {}) as Dictionary).get("key", "")), (bad[id] as Array).size(), "; ".join(bad[id])])
		var may := int(rows.size() * set_v[1])
		ok(set_v[2], n <= may, "%d of %d off by more than %.2f m, the worst by %.2f m; %d may be" % [n, rows.size(), HAND, worst, may])
