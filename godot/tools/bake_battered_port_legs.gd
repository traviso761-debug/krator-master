extends SceneTree
## Finds the ways on foot between Battered Port's streets and its doors and standing places, on the town as it is built, and writes
## them to data/battered-port/battered-port-legs.json (battered_port/bp_legs.gd says what is in it). Run it after bake_bp.js, and after
## a change to the kit's pieces, the ground or what is drawn to walk on (ten minutes):
##   python tools/harness.py lock --lane auto --stall 60 -- godot --headless --path godot --script res://tools/bake_battered_port_legs.gd
##
## A door is one of the piece's own (its nearest to the lot's front that can be walked to at street level), else the front of the lot.
## A standing place that cannot be walked to, on a roof, on a jetty across water or up a wall, is moved to the nearest that can be.
## Where more people come at once than a lot has standing places the crowd stands about it: how many come is counted in two days of the
## sim.
const Legs := preload("res://battered_port/bp_legs.gd")
const OUT := 0.5                 # m before a door: where somebody going in is last seen
const APART := 1.2               # m between two who stand in a crowd, at the least
const ROOM := 1.0                # m: its places lie as a sunflower's seeds do, the n-th at ROOM x sqrt(n), 3 m2 to each: there are
                                 # bodies for the nearest of a crowd only, and one that stood closer would end a few steps away
const LANE := 1.6                # m to each side of the middle of a street that a crowd leaves free
const SPARE := 1.25              # standing places to one who comes: more people than were counted may

var sim: Node3D
var town: RefCounted
var F: RefCounted
var lots := {}
var faults: Array = []
var moves: Array = []


func _initialize() -> void:
	Legs.off = true
	var scene: Node3D = (load("res://battered_port.tscn") as PackedScene).instantiate()
	scene.set("enable_crowd", false)
	root.add_child(scene)
	while scene.get("sim") == null:
		await process_frame
	await process_frame
	scene.set_process(false)
	scene.set_physics_process(false)
	sim = scene.get("sim")
	town = scene.get("town")
	F = sim.get("footing")
	var t0 := Time.get_ticks_msec()
	for L: Dictionary in town.call("_plan_lots"):
		lots[L["id"]] = L
	for b: Dictionary in sim.get("laid")["berths"]:
		sim.call("_berth_place", {"berth": b["id"]})
	var ids: Array = (sim.get("places") as Dictionary).keys()
	var most := _crowds()
	var doors := {}
	var spots := {}
	var moved := 0
	var n := 0
	for id: String in ids:
		var p: Dictionary = sim.get("places")[id]
		if str(p["kind"]) == "raid":
			continue
		doors[id] = _flat(_door(p))
		n += 1
		if bool(p["outdoor"]) and not (p["spots"] as Array).is_empty() and is_nan(float(p["y"])):
			# (the vault's people stand about its quays: the sim's _vault_spot)
			var got: Array = []
			for q: Vector2 in p["spots"]:
				var line := _spot(p, q, got)
				if line[0].distance_to(q) > 0.5:
					moved += 1
					moves.append("%s %s %s to %s, %.1f m" % [id, p["key"], q.snappedf(0.1), line[0], line[0].distance_to(q)])
				got.append(line)
			if most.get(id, 0) > got.size():
				_crowd(p, got, ceili(most[id] * SPARE))
				print("bake_battered_port_legs: %s %s: up to %d people at once, %d standing places" % [id, p["key"], most[id], got.size()])
			spots[id] = got.map(_flat)
			n += got.size()
	var laid := str(town.get("data_dir")) + str(town.get("laid_file"))
	var f := FileAccess.open(Legs.FILE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"format": "krator-town-legs", "version": 1, "from": "godot/tools/bake_battered_port_legs.gd", "laid": FileAccess.get_md5(laid),
		"doors": doors, "spots": spots}, "", true, true).replace("],", "],\n") + "\n")
	f.close()
	for s: String in faults:
		print("bake_battered_port_legs: ", s)
	print("bake_battered_port_legs: %d ways, from %d doors and %d standing places (%d of them moved), %d not clear, in %d s" % [n, doors.size(), n - doors.size(), moved,
		faults.size(), (Time.get_ticks_msec() - t0) / 1000])
	if OS.get_cmdline_user_args().has("--moves"):
		for s: String in moves:
			print("  moved: ", s)
	quit(0)


## how many people each place has at once, at the most, in two days of the sim: place id -> people
func _crowds() -> Dictionary:
	sim.set("footing", null)                 # (it is not asked where they stand, and is much quicker so)
	var most := {}
	var day := floorf(float(sim.get("clock_min")) / 1440.0) + 1.0
	for k in 96:
		sim.call("tick_frame", 0.0, day + k / 48, (k % 48) * 0.5, Vector3(1e6, 0.0, 1e6))
		for id: String in sim.get("places"):
			most[id] = maxi(most.get(id, 0), (sim.get("places")[id]["taken"] as Dictionary).size())
	sim.set("footing", F)
	return most


## more standing places for a crowd, `many` in all, outwards from the middle of those there are: not in a street's lane, in the yard of
## another lot, or where they would have to climb or wade to
func _crowd(p: Dictionary, got: Array, many: int) -> void:
	var home: Array = [lots[p["id"]]["id"]] if lots.has(p["id"]) else []
	var mid := Vector2.ZERO
	for line: PackedVector2Array in got:
		mid += line[0] / got.size()
	var n := 0
	while got.size() < many and n < 16000:
		var q := (mid + Vector2.from_angle(n * 2.39996) * ROOM * sqrt(n)).snappedf(0.01)
		n += 1
		if got.any(func(l: PackedVector2Array) -> bool: return l[0].distance_to(q) < APART) or _in_lane(q) or not F.call("stands", q) or _elsewhere(q, home):
			continue
		var w := _way(p, q)
		if not w.is_empty() and not w[1]:
			got.append(_sure(p, w[0], "crowd"))


func _in_lane(q: Vector2) -> bool:
	for w: Dictionary in sim.get("laid")["ways"]:
		var P: Array = w["pts"]
		for i in P.size() - 1:
			if absf(P[i][0] - q.x) < 30.0 and absf(P[i][1] - q.y) < 30.0 and \
					Geometry2D.get_closest_point_to_segment(q, Vector2(P[i][0], P[i][1]), Vector2(P[i + 1][0], P[i + 1][1])).distance_to(q) < LANE:
				return true
	return false


## is q in the yard of a lot that is not one of these
func _elsewhere(q: Vector2, home: Array) -> bool:
	return lots.values().any(func(L: Dictionary) -> bool:
		var at := (q - Vector2(L["x"], L["z"])).rotated(float(L.get("ry", 0.0)))
		return absf(at.x) < float(L["w"]) * 0.5 and absf(at.y) < float(L["d"]) * 0.5 and not home.has(L["id"]))


## the nodes a way from q may end at: those near it, `many` of them at most
func _goals(p: Dictionary, q: Vector2, reach: float, many: int) -> PackedVector2Array:
	var ok: Array = (sim.get("TIER_OK") as Dictionary).get(p["tier"], [p["tier"]])
	var pts: PackedVector2Array = sim.get("nav_pts")
	var near: Array = []
	for i in pts.size():
		if ok.has(str(sim.get("nav_tier")[i])):
			near.append([pts[i].distance_to(q), pts[i].snappedf(0.001)])         # (as it is written down)
	near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return PackedVector2Array(near.filter(func(a: Array) -> bool: return a[0] < near[0][0] + reach).slice(0, many).map(func(a: Array) -> Vector2: return a[1]))


## the way from q to a street: [its points from q on, is there none but through something, the first point clear of that]
func _way(p: Dictionary, q: Vector2) -> Array:
	for far: Array in [[40.0, 24], [120.0, 160]]:
		var to := _goals(p, q, far[0], far[1])
		var w: Dictionary = F.call("way", q, to, float(p["y"]))
		if w.is_empty():
			continue
		var line := PackedVector2Array([q])
		line.append_array(w["by"])
		line.append(to[w["to"]])
		if not w["through"] or far[1] > 24:
			return [line, w["through"], line[mini(int(w["out"]) + 1, line.size() - 1)]]
	return []


func _door(p: Dictionary) -> PackedVector2Array:
	var front: Vector2 = (p["door"] as Vector2).snappedf(0.01)
	var at: Array = []
	if lots.has(p["id"]):
		var L: Dictionary = lots[p["id"]]
		var P: Dictionary = town.get("city").protos.get("eternian:%s#%d" % [L["key"], int(L.get("v", 0))], {})
		for po: Dictionary in ((P.get("meta", {}) as Dictionary).get("lighting", {}) as Dictionary).get("portals", []):
			var o: Vector3 = town.call("_v3", po["pos"])
			var out := Vector2(sin(float(po["yaw"])), cos(float(po["yaw"]))) * OUT
			var q: Vector2 = (sim.call("_lot_local", L, o.x + out.x, o.z + out.y) as Vector2).snappedf(0.01)
			if str(po.get("kind", "door")) == "door" and absf(float(F.call("floor_at", q, p["y"])) - float(L["y"]) - o.y) < 1.0:
				at.append(q)
		at.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(front) < b.distance_to(front))
	at.append(front)
	for q: Vector2 in at:
		if is_nan(float(F.call("_dry", q, float(p["y"])))):
			continue
		var w := _way(p, q)
		if not w.is_empty() and not w[1]:
			return _sure(p, w[0], "door")
	var last := _way(p, front)
	return _sure(p, _way(p, last[2])[0], "door")


func _spot(p: Dictionary, laid: Vector2, others: Array) -> PackedVector2Array:
	var y := float(p["y"])
	var apart: Array = others.map(func(l: PackedVector2Array) -> Vector2: return l[0])
	var q: Vector2 = F.call("stand", laid.snappedf(0.01), y, 12.0, apart)
	var w := _way(p, q)
	if w[1]:
		# outside of what it is in: the nearest good place to where the way comes out
		var from: Vector2 = w[2]
		q = from
		for k in 1200:
			var at := (from + Vector2.from_angle(k * 2.39996) * 0.3 * sqrt(k)).snappedf(0.01)
			if apart.all(func(o: Vector2) -> bool: return o.distance_to(at) >= 0.7) and F.call("stands", at, y) and F.call("clear", from, at, y, y):
				q = at
				break
		w = _way(p, q)
	return _sure(p, w[0], "standing place")


## a way that is clear from end to end, or a line in the log: to the last hair as the town will read it
func _sure(p: Dictionary, found: PackedVector2Array, what: String) -> PackedVector2Array:
	var line := Legs.line(_flat(found))
	var y := float(p["y"])
	for i in line.size() - 1:
		if not F.call("clear", line[i], line[i + 1], y, y, 0.0, F.STEP):
			faults.append("%s %s: the way from its %s at %s is not clear between %s and %s" % [p["id"], p["key"], what, line[0], line[i], line[i + 1]])
			break
	return line


static func _flat(line: PackedVector2Array) -> Array:
	var out: Array = []
	for q in line:
		out.append(snappedf(q.x, 0.001))
		out.append(snappedf(q.y, 0.001))
	return out
