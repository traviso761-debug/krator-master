extends SceneTree
## Whether people can walk every way Battered Port's sim sends them by, headless:
##   godot --headless --path godot --script res://tests/battered_port_ways_test.gd
## The streets, lanes, stairs and quays between the nodes of the sim's ways, and the ways looked up between those and the doors and
## standing places (battered_port/bp_legs.gd): along each there is a dry floor, no step higher than KTownFooting.STEP and nothing
## solid across it, by the town as it is built; and so along the rides on the hoists, from their platforms up their beds, and before
## the hand carts, from the hoists' heads to every store. No tree stands on one. The ways looked up belong to the town that is laid now,
## and every place somebody goes to has one. Where the check must fail (the line that ran over the sea, a kiln, a wall) it is shown to.
const Legs := preload("res://battered_port/bp_legs.gd")

var fails := 0
var passes := 0
var F: RefCounted


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


## can one walk straight from one point to another
func _clear(a: Vector2, b: Vector2, ya: float = NAN, yb: float = NAN) -> bool:
	return F.call("clear", a, b, ya, yb, 0.0, F.STEP)


func _initialize() -> void:
	var scene: Node3D = (load("res://battered_port.tscn") as PackedScene).instantiate()
	scene.set("enable_crowd", false)
	root.add_child(scene)
	while scene.get("sim") == null:
		await process_frame
	await process_frame
	scene.set_process(false)
	scene.set_physics_process(false)
	var sim: Node3D = scene.get("sim")
	F = sim.get("footing")
	_streets(sim)
	_rides(sim)
	_ways(sim)
	_carts(sim)
	_trees(sim, scene.get("flora"))
	_faults(sim)
	print("battered_port_ways_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _streets(sim: Node3D) -> void:
	var pts: PackedVector2Array = sim.get("nav_pts")
	var ys: PackedFloat32Array = sim.get("nav_y")
	var laid: Array = sim.get("laid")["ways"]
	var way: PackedInt32Array = sim.get("nav_way")
	var bad: Array = []
	var n := 0
	for i in pts.size():
		for e: Array in sim.get("nav_adj")[i]:
			var j: int = e[0]
			if j < i or str(e[2]).begins_with("hoist"):
				continue                    # (_rides)
			n += 1
			if not _clear(pts[i], pts[j], ys[i], ys[j]):
				bad.append("%s %s to %s" % [laid[way[i]]["id"] if way[i] >= 0 else str(e[2]), pts[i], pts[j]])
	ok("every stretch of the streets can be walked", bad.is_empty() and n > 900, "%d of %d not%s" % [bad.size(), n, "".join(bad.slice(0, 12).map(func(s: String) -> String: return "; " + s))])


## the first and the last of each of a hoist's files, going up and going down: from its platform's node to their place on it, along the
## bed (a metre at a time) and off it to the node at the head. Nothing stands across them, and what is under them is the bed the sim has them
## on: its sleepers and the treads of the stair across it lie up to 0.45 m over its line. (Nobody climbs there: it is 2 m up a metre)
func _rides(sim: Node3D) -> void:
	var bad: Array = []
	var n := 0
	for h: Dictionary in sim.get("hoists"):
		var laid: Dictionary = sim.get("laid")["extras"]["hoists"][h["i"]]
		var on: Array = laid["boardWay"][0]
		for up: bool in [true, false]:
			for j in 2 * (sim.get("FILE_SIDE") as Array).size():
				var k: int = [0, int(sim.get("HOIST_PEOPLE")) - 1][j % 2]
				var a: Vector2 = sim.call("_in_file", h, k, up, false, j / 2)
				var b: Vector2 = sim.call("_in_file", h, k, up, true, j / 2)
				var line: Array = [[Vector2(on[0], on[1]), float(on[2])]]
				for i in ceili(a.distance_to(b)) + 1:
					var q := a.move_toward(b, i)
					line.append([q, sim.call("_bed_y", h, q.y)])
				line.append([h["top"], float(laid["top"]["y"])])
				for i in line.size() - 1:
					n += 1
					if absf(float(F.call("floor_at", line[i][0], line[i][1])) - line[i][1]) > 0.45 or not F.call("clear", line[i][0], line[i + 1][0], line[i][1], line[i + 1][1], 0.0, 1.0):
						bad.append("%s %s %d in lane %d, %s to %s" % [h["id"], "up" if up else "down", k, j / 2, line[i][0], line[i + 1][0]])
	ok("who rides a hoist stands on its platform and its bed all the way", bad.is_empty() and n > 8000, "%d of %d metres not%s" % [bad.size(), n, "".join(bad.slice(0, 12).map(func(s: String) -> String: return "; " + s))])


func _ways(sim: Node3D) -> void:
	var legs: RefCounted = sim.get("legs")
	ok("the ways to the doors and standing places were looked up in the town as it is laid", not legs.get("stale"), "else run tools/bake_battered_port_legs.gd")
	var P: Dictionary = sim.get("places")
	var pts: PackedVector2Array = sim.get("nav_pts")
	var bad: Array = []
	var off: Array = []                 # those that end at no node
	var none: Array = []                # places without: a way from the door for all, from their standing places for those out of doors
	var n := 0
	for id: String in P:
		var p: Dictionary = P[id]
		var y := float(p["y"])
		var lines: Array = p.get("ways", []) + ([p["way"]] if p.has("way") else [])
		var to: Array = p.get("ways_to", []) + ([p["way_to"]] if p.has("way") else [])
		if str(p["kind"]) != "raid" and (not p.has("way") or (bool(p["outdoor"]) and not (p["spots"] as Array).is_empty() and not p.has("ways"))):
			none.append(id)
		for k in lines.size():
			var line: PackedVector2Array = lines[k]
			n += 1
			if pts[to[k]].distance_to(line[-1]) > 0.01:
				off.append(id)
			for i in line.size() - 1:
				if not _clear(line[i], line[i + 1], y, y):
					bad.append("%s %s, %s to %s" % [id, p["key"], line[i], line[i + 1]])
					break
	ok("every way to a door or a standing place can be walked", bad.is_empty() and n > 2000, "%d of %d not%s" % [bad.size(), n, "".join(bad.slice(0, 12).map(func(s: String) -> String: return "; " + s))])
	ok("each ends on a street", off.is_empty(), "%d not: %s" % [off.size(), ", ".join(off.slice(0, 8))])
	ok("every place has one", none.is_empty(), "%d not: %s" % [none.size(), ", ".join(none.slice(0, 8))])


## the carters' ways: from every store of the rim to every hoist's head and every cart's bay and back, as their carts are led there
func _carts(sim: Node3D) -> void:
	var P: Dictionary = sim.get("places")
	var ends: Array = (sim.get("hoists") as Array).map(func(h: Dictionary) -> Vector2: return P[h["head"]]["door"])
	ends.append_array((sim.get("carts") as Array).map(func(c: Dictionary) -> Vector2: return c["bay"]))
	var seen := {}
	var bad: Array = []
	var lots := {}
	for id: String in P:
		if str(P[id]["tier"]) != "rim" or not bool(P[id]["store"]):
			continue
		for e: Vector2 in ends:
			var there: Dictionary = sim.call("_cart_leg", e, P[id]["door"], 0.0)
			var back: Dictionary = sim.call("_cart_leg", there.get("end", e), e, 0.0)
			if there.is_empty() or back.is_empty():
				bad.append("%s: no way" % id)
				continue
			for pts: Array in [there["pts"] + [there["hand"]], back["pts"] + [back["hand"]]]:
				for i in pts.size() - 1:
					var step := [pts[i], pts[i + 1]]
					if seen.has(step):
						continue
					seen[step] = true
					if not _clear(pts[i], pts[i + 1]):
						bad.append("%s, %s to %s" % [id, pts[i], pts[i + 1]])
			var lot: String = sim.call("building_clip_lot", there["end"])
			if lot != "":
				lots[id] = lot
	ok("a carter can walk every way a cart goes", bad.is_empty() and seen.size() > 1000, "%d of %d stretches not%s" % [bad.size(), seen.size(), "".join(bad.slice(0, 12).map(func(s: String) -> String: return "; " + s))])
	ok("a cart stops outside the lot it goes to", lots.is_empty(), "%s" % lots)


## the trees of the isle, which the footing does not know: no bark on a way between the ankles and the head of who walks there
func _trees(sim: Node3D, flora: Node) -> void:
	var bark := {}                      # 0.25 m cells of the plan -> how high the corners of the trunks in them are
	for n: Node in flora.get_children():
		if str(n.name).begins_with("Trunks"):
			for p: Vector3 in (n as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				bark.get_or_add(Vector2i((Vector2(p.x, p.z) * 4.0).floor()), []).append(p.y)
	var bad := {}
	for p: Dictionary in (sim.get("places") as Dictionary).values():
		for line: PackedVector2Array in p.get("ways", []) + ([p["way"]] if p.has("way") else []):
			for i in line.size() - 1:
				for k in ceili(line[i].distance_to(line[i + 1]) / 0.2) + 1:
					var q := line[i].move_toward(line[i + 1], k * 0.2)
					var up: Array = bark.get(Vector2i((q * 4.0).floor()), [])
					if up.is_empty() or bad.has(p["id"]):
						continue
					var y: float = F.call("floor_at", q, float(p["y"]))
					if up.any(func(b: float) -> bool: return b > y + 0.1 and b < y + F.HEAD):
						bad[p["id"]] = q
	ok("no tree stands on a way", bad.is_empty() and bark.size() > 10000, "%d cells of bark, on the ways to %d places %s" % [bark.size(), bad.size(), bad])


## what must not pass: the old straight line from the west boom tower over the harbour, the old passage to the vault over open water,
## a line through a pottery kiln, and through a villa's wall
func _faults(sim: Node3D) -> void:
	var P: Dictionary = sim.get("places")
	var L := {}
	for l: Dictionary in (sim.get("town") as RefCounted).call("_plan_lots"):
		L[l["id"]] = l
	var through := func(id: String) -> bool:
		var half := Vector2(0.0, float(L[id]["d"]) * 0.5 + 1.0)
		return _clear(sim.call("_lot_local", L[id], 0.0, half.y), sim.call("_lot_local", L[id], 0.0, -half.y))
	ok("a line over the harbour, one over the cave's water, one through a kiln and one through a villa are not",
		not _clear(Vector2(-57.0, 392.0), Vector2(-160.0, -120.0)) and not _clear(Vector2(-200.0, -60.0), Vector2(-245.0, -5.0)) and
		not through.call("rim:206") and not through.call("rim:10"), "rim:206 is an %s, rim:10 an %s" % [P["rim:206"]["key"], P["rim:10"]["key"]])
